
## Prerequisites

[pango]: https://www.gtk.org/docs/architecture/pango
[duckdb]: https://duckdb.org
[duckdb-install]: https://duckdb.org/docs/installation/?version=stable&environment=cli&platform=linux&download_method=package_manager

For a quick preflight check of (most) prerequisites need to work with the docma
repo, type `make req`.

=== "Python"

    **Docma** requires Python3.11.

=== "macOS"

    [Pango][pango] is required for the HTML to PDF process.

    ```bash
    brew install pango
    ```

    If [DuckDB][duckdb] data sources are used, install the DuckDB CLI.

    ```bash
    brew install duckdb
    ```

=== "Linux"

    [Pango][pango] is required for the HTML to PDF process.

    If [DuckDB][duckdb] data sources are used, [install the DuckDB
    CLI][duckdb-install]. The Python API will be installed automatically when
    **docma** is installed.

=== "DOS"

    **Docma** *might* work on DOS. How would I know? Why would I care?
    I guess you could try WSL 2. If you do, please let us know. 
