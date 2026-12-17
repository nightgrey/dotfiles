function local-code --wraps claude
    set -lx ANTHROPIC_BASE_URL "http://127.0.0.1:9655"
    set -lx ANTHROPIC_AUTH_TOKEN local

    set -lx ANTHROPIC_MODEL "qwen3.8-27B-mtp"
    set -lx ANTHROPIC_DEFAULT_OPUS_MODEL "qwen3.8-27B"
    set -lx ANTHROPIC_DEFAULT_SONNET_MODEL "$ANTHROPIC_MODEL"
    set -lx ANTHROPIC_DEFAULT_HAIKU_MODEL "$ANTHROPIC_MODEL"
    set -lx CLAUDE_CODE_EFFORT_LEVEL xhigh
    claude $argv
end
