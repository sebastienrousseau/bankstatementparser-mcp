# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""What the manual pages say that the parsers do not know.

``scripts/gen_cli_docs.py`` puts this beside the options and commands it
reads from each program's own parser. Every example here has been run.
"""

from __future__ import annotations

from dataclasses import dataclass

Terms = tuple[tuple[str, str], ...]


@dataclass(frozen=True)
class Page:
    """The hand-written part of one program's manual page."""

    program: str
    summary: str
    parser: str
    description: tuple[str, ...]
    exit_status: Terms
    examples: Terms
    see_also: tuple[str, ...]
    environment: Terms = ()
    files: Terms = ()


REPOSITORY = "https://github.com/sebastienrousseau/bankstatementparser-mcp"

PAGES = (
    Page(
        program="bankstatementparser-mcp",
        summary="MCP server for bank statement files",
        parser="bankstatementparser_mcp.completion:parser",
        description=(
            "bankstatementparser-mcp is a Model Context Protocol (MCP) "
            "server. It gives the tools of the bankstatementparser library "
            "to an AI assistant, which can then read, check and summarise "
            "bank statements.",
            "An MCP client starts it and speaks to it on the standard input "
            "and output. With --transport it listens for HTTP instead; that "
            "way has no sign-in, so keep it on this computer or behind a "
            "proxy that has one.",
        ),
        exit_status=(
            ("0", "The server ended, or printed its help or version."),
            ("1", "The server could not start, for example on a wrong port."),
            ("2", "The options are wrong."),
        ),
        examples=(
            (
                "Add the server to an MCP client, in the client's "
                "configuration:",
                '{ "mcpServers": { "bankstatementparser": '
                '{ "command": "bankstatementparser-mcp" } } }',
            ),
            (
                "Listen on this computer at http://127.0.0.1:8000/mcp:",
                "bankstatementparser-mcp --transport streamable-http",
            ),
            (
                "Listen on another port, for clients with HTTP+SSE:",
                "bankstatementparser-mcp --transport sse --port 8053",
            ),
            (
                "Check which version is installed:",
                "bankstatementparser-mcp --version",
            ),
        ),
        see_also=(
            "The core library and its command: bankstatementparser(1)",
            "https://github.com/sebastienrousseau/bankstatementparser-mcp",
        ),
    ),
)
