#!/usr/bin/env nu

def source-comments [file: path, ...selected: string]: nothing -> table {
    let lines = try {
        open --raw $file | lines
    } catch {|failure|
        error make {
            msg: $"Could not scan ($file): ($failure.msg)"
            label: {
                text: "source file"
                span: (metadata $file).span
            }
        }
    }
    $lines | enumerate | each {|line|
        let header = ($line.item
            | parse --regex '^\s*(?<prefix>--|//+|/\*+|\*|#)\s*(?<marker>EXPLANATION|KNOWLEDGE|DECLARATION|#WORKAROUND|#EXCUSE):\s*(?<comment>.*?)(?:\s*\*/)?\s*$'
            | get --optional 0)
        if $header == null {
            return null
        }
        let category = $header.marker | str replace '#' '' | str lowercase
        let tracked = $category in [workaround excuse]
        if $category not-in $selected {
            return null
        }

        let field_prefix = if $header.prefix == '#' {
            '^\s*#\s*'
        } else if $header.prefix == '--' {
            '^\s*--\s*'
        } else if ($header.prefix | str starts-with //) {
            '^\s*//+\s*'
        } else {
            '^\s*\*?\s*'
        }
        let date_line = $lines | get --optional ($line.index + 1)
        let status_line = $lines | get --optional ($line.index + 2)
        let date = if ($tracked and $date_line != null) {
            $date_line
            | parse --regex ($field_prefix + 'Date: (?<date>[0-9]{4}-[0-9]{2}-[0-9]{2})\s*$')
            | get --optional 0.date
        }
        let status = if ($tracked and $status_line != null) {
            $status_line
            | parse --regex ($field_prefix + 'Status:\s*(?<status>.*?)(?:\s*\*/)?\s*$')
            | get --optional 0.status
        }
        let order = if not $tracked { 0 } else if $date != null { 1 } else { 2 }
        {
            file: $file
            line: ($line.index + 1)
            category: $category
            date: $date
            status: $status
            comment: $header.comment
            order: $order
        }
    }
}

# List source comment labels and locations. Pass explanation, knowledge, declaration, workaround, or excuse to filter.
export def list-comments [...categories: string]: nothing -> table {
    let available = [explanation knowledge declaration workaround excuse]
    let selected = if ($categories | is-empty) { $available } else { $categories }
    let unknown = $selected | where $it not-in $available
    if ($unknown | is-not-empty) {
        error make {
            msg: $"Unknown comment category: ($unknown | str join ', '). Use ($available | str join ', ')."
            label: {
                text: "category arguments"
                span: (metadata $categories).span
            }
        }
    }

    git ls-files -z --cached --others --exclude-standard
    | split row (char nul)
    | where (($it in [nurfile .envrc .gitignore home/files/session/profile home/files/config/sway/config nixos/files/greetd/sway-config]
        or $it =~ '^(home/files/bin|nixos/files/git-hooks)/[^/]+$'
        or $it =~ '\.(css|cts|js|jsx|list|lua|mjs|mts|nix|nu|py|ron|rs|sh|toml|ts|tsx|yaml|yml)$')
        and ($it | path type) == file)
    | uniq
    | each {|file| source-comments $file ...$selected }
    | flatten
    | sort-by order date file line
    | reject --optional order
}

# List labeled source comments from the project root.
def main [
    ...categories: string # Filter by explanation, knowledge, declaration, workaround, or excuse.
]: nothing -> table {
    list-comments ...$categories
}
