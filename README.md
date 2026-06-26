# Loop Prompt Optimizer Codex Skill

This repository packages the `loop-prompt-optimizer` skill for Codex.

The skill turns rough prompts into loop-ready prompts with:

- a clear `/goal` line
- objective success checks
- stop conditions for success and blockers
- a repeatable act, verify, and adjust loop

## Install In Codex

Copy the `loop-prompt-optimizer` folder from this repository into your Codex skills folder:

```text
~/.codex/skills/loop-prompt-optimizer
```

On Windows, that is usually:

```text
C:\Users\<your-user>\.codex\skills\loop-prompt-optimizer
```

After copying it, restart Codex if the skill does not appear immediately.

## Use It

In Codex, ask:

```text
Use $loop-prompt-optimizer to turn this draft prompt into a loop-ready version:

<paste prompt here>
```

For Codex-targeted prompts, the skill keeps the final prompt under 4,000 characters and verifies the character count with `scripts/count_chars.sh`.

## What Is Included

- `loop-prompt-optimizer/SKILL.md` - the skill instructions
- `loop-prompt-optimizer/references/examples.md` - worked examples
- `loop-prompt-optimizer/scripts/count_chars.sh` - character-count checker for Codex prompts
- `loop-prompt-optimizer/agents/openai.yaml` - display metadata for OpenAI/Codex skill surfaces

## Public Sharing Note

This package contains only reusable skill instructions, examples, and a small helper script. It does not include private transcripts, client data, credentials, or local machine paths from Elliot's workspace.
