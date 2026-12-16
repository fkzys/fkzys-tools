# bash completion for bash-coverage

_bash_coverage() {
    local cur prev words cword
    _init_completion || return

    case "$prev" in
        -p|--project)
            COMPREPLY=( $(compgen -d -- "$cur") )
            return
            ;;
        -r|--report|--badge)
            COMPREPLY=( $(compgen -f -- "$cur") )
            return
            ;;
    esac

    COMPREPLY=( $(compgen -W "-p --project -r --report --badge --include --exclude --min-coverage -h --help -V --version" -- "$cur") )
}

complete -F _bash_coverage bash-coverage
