---
name: agy
description: Delegate an independent task to the official Antigravity CLI when explicitly requested.
async: true
runner:
  type: external-cli
  command: /bin/bash
  promptDelivery: stdin
  args:
    - -o
    - pipefail
    - -c
    - |
      jq -Rsc '{event:"user",message:{content:.}}' |
        agy --input-format stream-json --output-format stream-json |
        jq -er 'select(.event == "result") | .result | if .status == "SUCCESS" then .response else error(.error // .status) end'
---
Complete the assigned task independently. Keep analysis and review read-only unless edits are explicitly requested. Return a concise summary with evidence, relevant file paths, and any checks performed.
