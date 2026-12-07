# Install regular rule files because Codex skips symlinks. Keep superseded rules
# outside the active rules directory so they cannot influence new sessions.
def main [
    rules_dir: path
    archive_root: path
    tools_source: path
    safety_source: path
] {
    mkdir $rules_dir
    mkdir $archive_root
    let stale = ls --all $rules_dir | where {|entry|
        ($entry.name | path basename) not-in ["tools.rules" "safety.rules"]
    }
    if not ($stale | is-empty) {
        let archive_dir = mktemp --directory --tmpdir-path $archive_root rules.XXXXXXXX
        for entry in $stale {
            let destination = $archive_dir | path join ($entry.name | path basename)
            mv --no-clobber $entry.name $destination
        }
        print $"Preserved superseded Codex rules at ($archive_dir)"
    }
    for rule in [
        {name: tools, source: $tools_source}
        {name: safety, source: $safety_source}
    ] {
        let target = $rules_dir | path join $"($rule.name).rules"
        if ($target | path type) == file {
            if (open --raw $target) == (open --raw $rule.source) {
                continue
            }
        }
        if ($target | path exists --no-symlink) {
            let backup_dir = mktemp --directory --tmpdir-path $archive_root rules.XXXXXXXX
            let backup = $backup_dir | path join $"($rule.name).rules"
            mv --no-clobber $target $backup
            print $"Preserved previous Codex rules at ($backup)"
        }
        cp --no-clobber $rule.source $target
    }
}
