# Archive the two former managed rule files so new Codex sessions do not load them.
def main [rules_dir: path, archive_root: path] {
    let managed = ["tools.rules" "safety.rules"]
    let existing = ($managed
        | each {|name| $rules_dir | path join $name }
        | where {|path| $path | path exists --no-symlink })
    if ($existing | is-empty) {
        return
    }

    mkdir $archive_root
    let archive_dir = mktemp --directory --tmpdir-path $archive_root rules-retired.XXXXXXXX
    for path in $existing {
        mv --no-clobber $path ($archive_dir | path join ($path | path basename))
    }
    print $"Archived retired Codex rules at ($archive_dir)"
}
