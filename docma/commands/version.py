"""Handler for version CLI command."""

from __future__ import annotations

from argparse import Namespace

from docma import __version__, __version_info__
from .__common__ import CliCommand


# ------------------------------------------------------------------------------
@CliCommand.register('version')
class Info(CliCommand):
    """Print docma version information."""

    help_ = 'Print docma version information.'

    # --------------------------------------------------------------------------
    def add_arguments(self) -> None:
        """Add arguments to the command handler."""

        self.argp.add_argument(
            '-a',
            '--all',
            action='store_true',
            help='Print additional information about docma template version support.',
        )

    # --------------------------------------------------------------------------
    @staticmethod
    def execute(args: Namespace) -> None:
        """Execute the CLI command with the specified arguments."""

        if args.all:
            read_versions = ', '.join(str(v) for v in __version_info__['template']['read'])
            print(f'Docma version:           {__version__}')
            print(f'Writes template version: {__version_info__["template"]["write"]}')
            print(f'Reads template versions: {read_versions}')
        else:
            print(__version__)
