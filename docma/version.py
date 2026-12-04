"""Version information for docma."""

from __future__ import annotations

__version__ = '3.0.0'
__version_info__ = {
    'docma': __version__,
    'template': {
        # This version of docma writes this template format version ...
        'write': 2,
        # This version of docma can read these template format versions ...
        'read': [2],
    },
}


# ------------------------------------------------------------------------------
if __name__ == '__main__':
    print(__version__)
