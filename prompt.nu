# vim: ft=nu,shiftwidth=2,tabstop=2,expandtab
###### prompt changes

# windows logo for windows, tux for anything else
let prompt_char = if (uname | get operating-system) has "Windows" { "\u{e70f}" } else { "\u{e712}" }
def line [color: string] { $'(ansi $color)(ansi reset)(char newline)' }

def the_time [] {
  $"(ansi yd)(ansi u) (date now | format date '%H:%M:%S')(ansi reset)"
}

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

def last_exit_line [] {
  let ec = $env.LAST_EXIT_CODE
  let results_color = if ($ec == 0) { ansi green } else { ansi rb }
  let cmd_time = $env.CMD_DURATION_MS | into int
  let time_section = if ($cmd_time > 500) {
    $": ($cmd_time | into duration --unit ms)"
  } else { '' }
  let exit_code_section = if ($ec != 0) {
    $"󰈆: ($ec)"
  } else { '' }
  let text = [$time_section, $exit_code_section] | where { $in != '' } | str join ' | '
  let ret = if ($text != '') {
    $"(line 'grey19')($results_color)($text)(ansi reset)(char newline)"
  } else { '' }

  return $ret
}

# disable osc2 title setting, since we are doing it ourselves
$env.config.shell_integration."osc2" = false
$env.config.hooks.pre_execution = $env.config.hooks.pre_execution | append [
  {
    let cl = commandline | split row ' ' | take while { not ($in | str starts-with '-')} | str join ' '
    let path = abbreviate_path $env.PWD
    print -n $"(ansi title)($path) ($cl)(ansi st)"
  }
]

$env.PROMPT_COMMAND = {||
  let abbreviated_dir = abbreviate_path $env.PWD
  let set_title = $"(ansi title)($abbreviated_dir)(ansi st)"

  let path_color = (if (is-admin) { ansi red_bold } else { ansi green_bold })
  let path_segment = $"($path_color)($abbreviated_dir)(ansi reset)"

  let mem = sys mem | select available total | $'(ansi yellow)mem: ($in.available / $in.total * 100 | math floor)% free(ansi reset)|'

  let user = do {
    let uvar = [USERNAME USER] | where {|k| $k in $env }
    if ($uvar | is-not-empty) {
      $'($env | get ($uvar | first))@'
    } else {
      ''
    }
  }

  $'($set_title)(last_exit_line)(line 'grey62')($mem)($user)($path_segment)(char newline)($prompt_char) '
}

$env.PROMPT_INDICATOR = ' '
$env.PROMPT_INDICATOR_VI_INSERT = ' '
$env.PROMPT_INDICATOR_VI_NORMAL = '| '
$env.TRANSIENT_PROMPT_COMMAND = { $'(last_exit_line)(line 'grey62')(the_time)(char newline)' }

$env.PROMPT_COMMAND_RIGHT = ''
$env.TRANSIENT_PROMPT_COMMAND_RIGHT = ''

