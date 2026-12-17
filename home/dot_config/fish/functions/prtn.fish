function prtn --description "List installed Proton versions and their paths"
    set -l search_dirs \
        ~/.local/share/Steam/compatibilitytools.d \
        ~/.local/share/umu/compatibilitytools \
        /usr/share/steam/compatibilitytools.d \
        ~/.local/share/lutris/runners/wine

    set -l found 0

    for dir in $search_dirs
        test -d $dir; or continue

        for proton in $dir/*/proton
            test -f $proton; or continue

            #set -l name (basename (dirname $proton))
            set -l path (dirname $proton)

            printf '%s\n' $path
            set found 1
        end
    end

    if test $found -eq 0
        echo "No Proton versions found." >&2
        echo "Searched:" >&2
        for dir in $search_dirs
            echo "  $dir" >&2
        end
        return 1
    end
end
