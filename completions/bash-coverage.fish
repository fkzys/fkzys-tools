complete -c bash-coverage -f

complete -c bash-coverage -s h -l help -d 'Show help'
complete -c bash-coverage -s V -l version -d 'Show version'
complete -c bash-coverage -s p -l project -r -d 'Run tests from project root' \
    -a '(__fish_complete_directories)'
complete -c bash-coverage -s r -l report -r -d 'Write report to file'
complete -c bash-coverage -l badge -r -d 'Write shields.io endpoint JSON'
complete -c bash-coverage -l include -r -d 'Track files matching pattern'
complete -c bash-coverage -l exclude -r -d 'Skip files matching pattern'
complete -c bash-coverage -l min-coverage -r -d 'Minimum coverage percent'
