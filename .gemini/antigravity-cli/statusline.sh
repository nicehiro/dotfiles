#!/usr/bin/env bash

{
    IFS= read -r width
    IFS= read -r cwd
    IFS= read -r right
} < <(jq -r '
  def compact:
    if . >= 1000000 then "\(. / 100000 | round / 10)M"
    elif . >= 10000 then "\(. / 1000 | round)k"
    elif . >= 1000 then "\(. / 100 | round / 10)k"
    else tostring end;
  (.model.display_name // .model.id // "agy" | ascii_downcase
    | sub(" \\(.*\\)$"; "") | gsub(" +"; "-")) as $model |
  (if $model | startswith("claude") then "3p-5h" else "gemini-5h" end) as $bucket |
  .quota[$bucket].remaining_fraction as $quota |
  .context_window as $ctx |
  ($ctx.context_window_size // 0) as $size |
  (.terminal_width // 80),
  (.cwd // "" | gsub("[[:cntrl:]]"; "")),
  ([$model,
    (if $size > 0 then
      (($size * ($ctx.used_percentage // 0) / 100 | round | compact) + "/" + ($size | compact))
    else null end),
    (if $quota != null then "\($quota * 100 | round)%" else null end),
    .model.effort] | map(select(. != null and . != "")) | join(" • "))
')

width=${width:-80}
left=${cwd/#"$HOME"/\~}
if branch=$(git -C "$cwd" symbolic-ref --short -q HEAD 2>/dev/null); then
    left+=" ($branch)"
fi

while (( ${#right} > width )) && [[ $right == *' • '* ]]; do
    right=${right% • *}
done
right=${right:0:width}
room=$((width - ${#right}))
if (( ${#left} >= room )); then
    left=${cwd##*/}
fi
cols=${#left}
if (( cols >= room )); then
    left=''
    cols=0
fi
printf '\033[38;2;92;99;112m%s%*s%s\033[0m\n' "$left" "$((room - cols))" '' "$right"
