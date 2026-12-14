#!@nu@ --no-config-file

# Render the final-response footer from the skills reported for this prompt.
def main [
    ...skills: string # Names of the skills applied to the current prompt.
]: nothing -> string {
    if ($skills | any {|name| $name == "None" or ($name !~ '^[A-Za-z0-9][A-Za-z0-9_.:-]*$') }) {
        error make {
            msg: "Pass skill names as separate arguments, or pass no arguments for None"
        }
    }

    let names = if ($skills | is-empty) {
        "None"
    } else {
        $skills | uniq | str join ", "
    }
    $"Skills applied: ($names)"
}
