function pkg --description 'Package utilities'
    # Check if yay is available
    if not command -q yay
        echo "Error: yay not found" >&2
        return 1
    end

    set -l CACHE_FILE "/tmp/pkg-sizes.cache"
    set -l CACHE_TTL (math "60 * 30") # 30 minutes

    # Formatting options for `--print-format` (pacman, yay, paru)
    # "%a" for arch
    # "%b" for builddate
    # "%d" for description
    # "%e" for pkgbase
    # "%f" for filename
    # "%g" for base64 encoded PGP signature
    # "%h" for sha256sum
    # "%m" for md5sum
    # "%n" for pkgname
    # "%p" for packager
    # "%v" for pkgver
    # "%l" for location
    # "%r" for repository
    # "%s" for size
    # "%C" for checkdepends
    # "%D" for depends
    # "%G" for groups
    # "%H" for conflicts
    # "%L" for licenses
    # "%M" for makedepends
    # "%O" for optional depends
    # "%P" for provides and "%R" for replaces.
    switch $argv[1]

        case clean clear
            rm $CACHE_FILE 2>/dev/null
            echo "Cache cleared."
        case info
            set -l pkg $argv[2]

            set -l info (pkg json $pkg)

            set -l name $(echo $info | jq -r '.name')
            set -l ver $(echo $info | jq -r 'version')
            set -l repo $(echo $info | jq -r '.repository')
            set -l desc $(echo $info | jq -r '.description')
            set -l url $(echo $info | jq -r '.url')
            set -l size $(echo $info | jq -r '.size')
            set -l deps $(echo $info | jq -r '.dependencies.required')
            set -l opt_deps $(echo $info | jq -r '.dependencies.optional')

            # --- Output ---
            set_color brwhite
            echo "╔═══════════════════════════════════════════════╗"
            echo "║ Package Information                           ║"
            echo "╚═══════════════════════════════════════════════╝"
            set_color normal

            printf "%-14s " "Package:"
            set_color brwhite
            echo $name
            set_color normal

            if test -n "$desc"
                printf "%-14s " "Description:"
                set_color white
                echo $desc
                set_color normal
            end

            printf "%-14s " "Version:"
            set_color yellow
            echo $ver
            set_color normal

            printf "%-14s " "Repository:"
            set_color brgreen
            echo $repo
            set_color normal

            printf "%-14s " "Size:"
            set_color blue
            echo "$size MiB"
            set_color normal

            if test -n "$url"
                printf "%-14s " "URL:"
                set_color brblue
                echo $url
                set_color normal
            end

            # Dependencies
            if test -n "$deps"
                echo ""
                echo "$(set_color bryellow)Dependencies:$(set_color normal)"
                for dep in $(string split " " $deps | uniq)
                    set -l desc $(yay -S --print-format "%d" $dep 2>/dev/null)
                    if test -z "$desc"
                        echo "- $(set_color white)$dep$(set_color normal)"
                    else
                        echo "- $(set_color white)$dep$(set_color normal) ($desc)"
                    end
                end
            end

            if test -n "$opt_deps"
                echo
                echo "$(set_color brblue)Optional Dependencies:$(set_color normal)"

                for dep in $(string replace ':' '' $(string split ": " $(string match --all -r '(\w+):' $opt_deps)) | uniq)
                    set -l desc $(yay -S --print-format "%d" $dep 2>/dev/null)
                    if test -z "$desc"
                        echo "- $(set_color white)$dep$(set_color normal)"
                    else
                        echo "- $(set_color white)$dep$(set_color normal) ($desc)"
                    end

                end
            end
        case json
            set -l pkg $argv[2]

            set data (yay -Su --print-format "%a
%b
%d
%e
%f
%g
%h
%m
%n
%p
%v
%l
%r
%s
%C
%D
%G
%H
%L
%M
%O
%P
%R" $pkg 2>/dev/null)

            if test $status -ne 0
                echo "Error: yay failed to retrieve package info" >&2
                return 1
            end

            if test -z "$data"
                echo "Error: No package info found for '$pkg'" >&2
                return 1
            end

            set json

            # Build JSON object
            set --append json "{"

            set --append json "\"name\": \"$data[9]\","
            set --append json "\"description\": \"$data[3]\","

            set --append json "\"version\": \"$data[11]\","
            set --append json "\"size\": \"$data[14]\","
            set --append json "\"repository\": \"$data[13]\","
            set --append json "\"dependencies\": {"
            set --append json "\"required\": \"$data[16]\","
            set --append json "\"optional\": \"$data[21]\","
            set --append json "\"check\": \"$data[15]\","
            set --append json "\"make\": \"$data[20]\""
            set --append json "},"
            set --append json "\"groups\": \"$data[17]\","
            set --append json "\"conflicts\": \"$data[18]\","
            set --append json "\"provides\": \"$data[22]\","
            set --append json "\"replaces\": \"$data[23]\","

            set --append json "\"arch\": \"$data[1]\","
            set --append json "\"buildddate\": \"$data[2]\","
            set --append json "\"packager\": \"$data[10]\","
            set --append json "\"base\": \"$data[4]\","
            set --append json "\"filename\": \"$data[5]\","
            set --append json "\"signature\": \"$data[6]\","
            set --append json "\"sha256sum\": \"$data[7]\","
            set --append json "\"md5sum\": \"$data[8]\","
            set --append json "\"location\": \"$data[12]\","
            set --append json "\"licenses\": \"$data[19]\""
            set --append json "}"

            echo $json | jq
        case updates sizes
            set -l packages $(yay -Su --print-format "%s %n (%r)" | sort -h)
            echo "Fetching..."

            if test $status -ne 0
                set_color red
                echo "Something went wrong."
                set_color normal
                return 1
            end

            # if no packages are found, exit
            if test (count $packages) -eq 0
                set_color green
                echo "🥳 You are up to date!"
                set_color normal
                return 1
            end

            # Build and display results
            set -l bytes 0
            set -l count 0
            set -l results

            for line in $packages
                set -l size (echo $line | awk '{print $1}')
                set -l name (echo $line | awk '{print $2}')
                set -l repo (echo $line | awk '{print $3}' | tr -d '()')

                if test -n "$size"; and test -n "$name"
                    set bytes (math "$bytes + $size")
                    set count (math "$count + 1")
                    set size_human (numfmt --to=iec --suffix=B $size)
                    set results $results "$size_human|$name|$repo"
                end
            end

            printf '%s\n' $results | sort -h | column -s "|" --table --table-column "name=Size,color=green,right" --table-column "name=Package,color=white" --table-column "name=Repo,color=grey"
            echo
            echo "$(set_color red)==> $(set_color red)$(numfmt --to=iec --suffix=B --format="%.1f" $bytes)$(set_color normal)"
            echo "$(set_color yellow)==> $count packages$(set_color normal)"
        case update-system
            # Update the system
            paru -Syu --newsonupgrade --removemake
        case update-aur
            # Update the AUR
            paru -Sau --newsonupgrade --removemake

        case '*' # Fallback
            echo "Unknown subcommand: $argv[1]" >&2
            echo "Usage: pkg [info|deps|optional|sizes|updates|uppdate-system|update-aur|clear] <package-name>" >&2
            return 1
    end
end

complete --command pkg --no-files
complete -c pkg -f -n "not __fish_seen_subcommand_from info deps optional size updates" \
    -a "info\t'Show package information' \
        json\t'Show JSON package information' \
        deps\t'List dependencies of a package' \
        optional\t'List optional dependencies of a package' \
        updates\t'List packages marked for upgrade with sizes'
        uppdate-system\t'Update the system'
        update-aur\t'Update the AUR'
        clear\t'Clear the cache'"

# For `deps`, `optional` and `size`, complete with available package names
for sub in info deps optional size updates json
    complete -c pkg -f -n "__fish_seen_subcommand_from $sub" \
        -a "(__fish_print_packages)"
end
