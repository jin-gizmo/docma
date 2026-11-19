"""DB utilities."""

from __future__ import annotations

from importlib import import_module


# ------------------------------------------------------------------------------
def get_paramstyle_from_conn(conn) -> str | None:
    """
    Try to get the DBAPI paramstyle from a database connection in a driver independent way.

    DBAPI 2.0 implementations show very little consistency. Dodgy as. Works for
    a few of the common ones.

    :param conn:    A DBAPI 2.0 database connection.
    :return:        The paramstyle from the DBAPI 2.0 connection or None if it
                    cannot be determined.
    """

    base_module_name, *_ = type(conn).__module__.split('.', 1)
    base_db_module = import_module(base_module_name)
    return getattr(base_db_module, 'paramstyle', None)
