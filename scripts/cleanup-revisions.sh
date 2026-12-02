#!/usr/bin/env bash
# Run only AFTER terraform destroy. Deregisters and requests deletion of task revisions
# left by Jenkins (including bootstrap), without touching other project families.
set -Eeuo pipefail
: "${CLUSTER:?Set CLUSTER to the destroyed cluster name}"
export AWS_PAGER=""
for svc in time profile frontend; do
  family="$CLUSTER-$svc"
  for state in ACTIVE INACTIVE; do
    while IFS= read -r arn; do
      [[ "$arn" == *":task-definition/$family:"* ]] || continue
      if [[ "$state" == ACTIVE ]]; then aws ecs deregister-task-definition --task-definition "$arn" >/dev/null; fi
      aws ecs delete-task-definitions --task-definitions "$arn" >/dev/null
    done < <(aws ecs list-task-definitions --family-prefix "$family" --status "$state" --output json | jq -r '.taskDefinitionArns[]')
  done
done