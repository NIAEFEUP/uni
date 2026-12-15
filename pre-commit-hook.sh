#!/bin/sh
set -e
mkdir -p .git/hooks
cat > .git/hooks/pre-commit <<'EOF'
#!/bin/sh
set -e

git diff --cached --name-only --diff-filter=ACMR -z -- '*.dart' ':!*.g.dart' ':!*.mocks.dart' |
  xargs -0 sh -ec '
    [ "$#" -gt 0 ] || exit 0
    fvm dart format -- "$@"
    git add -- "$@"
  ' sh
EOF

chmod +x .git/hooks/pre-commit
