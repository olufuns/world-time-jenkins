#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
: "${AWS_REGION:?Set AWS_REGION}" "${CLUSTER:?Set CLUSTER}" "${IMAGE_TAG:?Set IMAGE_TAG}" "${APP_URL:?Set APP_URL}"
export AWS_DEFAULT_REGION="$AWS_REGION" AWS_PAGER=""
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
REGISTRY="$ACCOUNT.dkr.ecr.$AWS_REGION.amazonaws.com"
mkdir -p reports
services=(time profile frontend)
declare -A previous counts target
changed=()
main_pid=$BASHPID
rollback(){
  local rc=$1
  trap - ERR
  set +e
  echo 'Deployment failed; restoring previous task revisions and counts.' >&2
  for ((i=${#changed[@]}-1;i>=0;i--)); do
    svc=${changed[i]}
    aws ecs update-service --cluster "$CLUSTER" --service "$CLUSTER-$svc" --task-definition "${previous[$svc]}" --desired-count "${counts[$svc]}" >/dev/null || echo "Manual rollback needed: $svc" >&2
  done
  if ((${#changed[@]})); then
    names=(); for svc in "${changed[@]}"; do names+=("$CLUSTER-$svc"); done
    aws ecs wait services-stable --cluster "$CLUSTER" --services "${names[@]}" || echo 'Rollback stability not confirmed' >&2
  fi
  exit "$rc"
}
trap 'rc=$?; if [[ $BASHPID == "$main_pid" ]]; then rollback "$rc"; fi' ERR
for svc in "${services[@]}"; do
  info=$(aws ecs describe-services --cluster "$CLUSTER" --services "$CLUSTER-$svc")
  previous[$svc]=$(jq -er '.services[0].taskDefinition' <<<"$info")
  counts[$svc]=$(jq -er '.services[0].desiredCount' <<<"$info")
  digest=$(aws ecr describe-images --repository-name "$CLUSTER/$svc" --image-ids imageTag="$IMAGE_TAG" --query 'imageDetails[0].imageDigest' --output text)
  [[ "$digest" == sha256:* ]]
  image="$REGISTRY/$CLUSTER/$svc@$digest"
  aws ecs describe-task-definition --task-definition "${previous[$svc]}" --query taskDefinition --output json | jq --arg image "$image" 'del(.taskDefinitionArn,.revision,.status,.requiresAttributes,.compatibilities,.registeredAt,.registeredBy,.deregisteredAt) | .containerDefinitions[0].image=$image' > "reports/$svc-task.json"
  target[$svc]=$(aws ecs register-task-definition --cli-input-json "file://reports/$svc-task.json" --query 'taskDefinition.taskDefinitionArn' --output text)
done
for svc in "${services[@]}"; do
  changed+=("$svc")
  count=${counts[$svc]}; (( count > 0 )) || count=1
  aws ecs update-service --cluster "$CLUSTER" --service "$CLUSTER-$svc" --task-definition "${target[$svc]}" --desired-count "$count" >/dev/null
done
aws ecs wait services-stable --cluster "$CLUSTER" --services "$CLUSTER-time" "$CLUSTER-profile" "$CLUSTER-frontend"
for svc in "${services[@]}"; do
  current=$(aws ecs describe-services --cluster "$CLUSTER" --services "$CLUSTER-$svc" --query 'services[0].taskDefinition' --output text)
  [[ "$current" == "${target[$svc]}" ]] || { echo "Unexpected revision for $svc" >&2; false; }
done
bash scripts/smoke.sh "$APP_URL"
trap - ERR
printf 'Deployment succeeded: %s\n' "$APP_URL"
