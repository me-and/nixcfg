def increment: . + 1;
. / "\n"
| .[1:] as $ready_uuids
| .[0] | fromjson
| reduce .[] as $task (
    {all: 0, in: 0, wf: 0, act: 0, T: 0, H: 0, M: 0, "-": 0, L: 0};
    .all |= increment
    | if any($task.tags[]; . == "inbox")
      then .in |= increment
      elif any($ready_uuids[]; . == $task.uuid)
      then
        if any($task.tags[]; . == "waitingfor")
        then .wf |= increment
        else
          .act |= increment
          | if $task.urgency >= 15
            then .T |= increment
            elif $task.urgency >= 6
            then .H |= increment
            elif $task.urgency >= 1.8
            then .M |= increment
            elif $task.urgency >= 0
            then .["-"] |= increment
            else .L |= increment
            end
        end
      end
  ) as $results
| ["all", "in", "wf", "act", "T", "H", "M", "-", "L"]
| map(. + " \($results[.])")
| join(" | ")

# vim: ts=2 et
