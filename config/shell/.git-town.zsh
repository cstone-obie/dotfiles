# Functions, not aliases, so they also exist in non-interactive shells (see .zshenv).
ghack()     { git town hack "$@"; }
gsw()       { git town switch "$@"; }
gswitch()   { git town switch "$@"; }
gsync()     { git town sync "$@"; }
gsyncall()  { git town sync --all "$@"; }
gappend()   { git town append "$@"; }
gprepend()  { git town prepend "$@"; }
gpropose()  { git town propose "$@"; }
gdetach()   { git town detach "$@"; }
