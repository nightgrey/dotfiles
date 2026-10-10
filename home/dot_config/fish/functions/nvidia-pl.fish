function nvidia-pl
    # ─────────────────────────────────────────────────────────────
    # No arguments: Query current power limit
    # ─────────────────────────────────────────────────────────────
    if not set -q argv[1]
        set current (sudo nvidia-smi --query-gpu=power.limit --format=csv,noheader 2>/dev/null | string trim)
        if test -n "$current"
            printf "Current power limit: \x1B[1m$current\x1B[0m"
        else
            printf "✗ Failed to query power limit."
            return 1
        end
        return
    end

    # ─────────────────────────────────────────────────────────────
    # Route arguments
    # ─────────────────────────────────────────────────────────────
    switch $argv[1]
        case reset default clear 0
            sudo nvidia-smi -pl 500 >/dev/null 2>&1
            if test $status -eq 0
                printf "✓ Power limit reset to default (\x1B[1m500 W\x1B[0m)"
            else
                printf "✗ Failed to reset power limit."
                return 1
            end

        case help -h --help
            echo "Usage: nvidia-pl <watt>"
            echo "  (no args) -> Show current power limit"
            echo "  <watt>    -> Set power limit (150..500 W)"
            echo "  reset     -> Reset power limit (500W)"
            echo
            echo "You can also use 'default', 'clear' or '0' to reset the power limit."

        case '*'
            set requested $argv[1]
            set val $argv[1]

            # Validate numeric input
            if not string match -qr '^\d+(\.\d+)?$' $val
                printf "✗ Invalid power limit '$val'. Must be a number."
                return 1
            end

            # Clamp to hardware bounds (150W - 500W)
            if test $val -lt 150
                set val 150
            else if test $val -gt 500
                set val 500
            end

            # Apply limit silently
            sudo nvidia-smi -pl $val >/dev/null 2>&1
            if test $status -eq 0
                printf "✓ Power limit set to \x1B[1m$val W\x1B[0m"
            else
                printf "✗ Failed to set power limit."
                return 1
            end
    end
end
