# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT

Output .github/demo.gif

Set Shell "bash"
Set FontSize 15
Set Width 1200
Set Height 600
Set Padding 20
Set Theme "Catppuccin Mocha"
Set TypingSpeed 35ms

Hide
Type "export PS1='$ ' && clear"
Enter
Show

Type "poetry run bankstatementparser-mcp --version"
Enter
Wait /\$$/
Sleep 1s

Type "poetry run python examples/01_mcp_tools.py"
Enter
Wait /\$$/
Sleep 2s

Type "poetry run python examples/02_validate_pipeline.py"
Enter
Wait /\$$/
Sleep 4s
