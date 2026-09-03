###### prompt changes

# windows logo for windows, tux for anything else
let prompt_char = if (uname | get operating-system) has "Windows" { "\u{e70f}" } else { "\u{e712}" }

def abbreviate_path [dir: string] {
  let homed_dir = match (do -i { $dir | path relative-to ('~' | path expand) }) {
      null => $env.PWD
      '' => '~'
      $relative_pwd => ([~ $relative_pwd] | path join)
  }

  let segments = $homed_dir | path split
  let x = ($segments | drop 1 | each {str substring 0..1}) | append [($segments | last)] | path join
  return $x
}

# disable osc2 title setting, since we are doing it ourselves
$env.config.shell_integration."osc2" = false
$env.config.hooks.pre_execution = $env.config.hooks.pre_execution | append [
  {
    let cl = commandline | split row ' ' | take while { not ($in | str starts-with '-')} | str join ' '
    let path = abbreviate_path $env.PWD
    print $"(ansi title)($path) ($cl)(ansi st)"
  }
]

$env.PROMPT_COMMAND = {||
    let abbreviated_dir = abbreviate_path $env.PWD

    let path_color = (if (is-admin) { ansi red_bold } else { ansi green_bold })
    let path_segment = $"($path_color)($abbreviated_dir)(ansi reset)"

    let last_exit_code = if ($env.LAST_EXIT_CODE != 0) {([
        (ansi rb)
        '❌: '
        ($env.LAST_EXIT_CODE)
        (ansi reset)
        '|'
    ] | str join)
    } else { '' }

    let mem = sys mem | select available total | $'(ansi yellow)mem: ($in.available / $in.total * 100 | math floor)% free(ansi reset)|'

    let user = do {
        let uvar = [USERNAME USER] | where {|k| $k in $env }
        if ($uvar | is-not-empty) {
            $'($env | get ($uvar | first))@'
        } else {
            ''
        }
    }

    $'(ansi title)($abbreviated_dir)(ansi st)($last_exit_code)($mem)($user)($path_segment)(char newline)($prompt_char) '
}

$env.PROMPT_INDICATOR = ' '
$env.PROMPT_INDICATOR_VI_INSERT = ' '
$env.PROMPT_INDICATOR_VI_NORMAL = '| '
$env.TRANSIENT_PROMPT_COMMAND = ''

$env.PROMPT_COMMAND_RIGHT = ''

$env.TRANSIENT_PROMPT_COMMAND_RIGHT = ''

