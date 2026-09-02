function local-code --wraps claude
    set -lx ANTHROPIC_BASE_URL "http://127.0.0.1:8080"
    set -lx ANTHROPIC_AUTH_TOKEN local

    set -lx ANTHROPIC_MODEL "qwen3.6/27B"
    set -lx ANTHROPIC_DEFAULT_OPUS_MODEL "qwen3.6/27B"
    set -lx ANTHROPIC_DEFAULT_SONNET_MODEL gemma-4
    set -lx ANTHROPIC_DEFAULT_HAIKU_MODEL "qwen3.6/qwythos/9B"
    set -lx CLAUDE_CODE_SUBAGENT_MODEL "qwen3.6/qwythos/9B"
    set -lx CLAUDE_CODE_EFFORT_LEVEL max
    claude $argv
end
