# Download the PBS monthly reviews

Downloads one review per month into `dest_dir`, trying the candidate
addresses of
[`ismi_pk_review_urls`](https://myaseen208.com/ismi/reference/ismi_pk_review_urls.md)
(or those given) until a file that starts like a PDF or a Word document
arrives. Files already in `dest_dir` are kept. Runs on any computer that
can reach <https://www.pbs.gov.pk>.

## Usage

``` r
ismi_pk_download(months, dest_dir, urls = NULL, quiet = FALSE)
```

## Arguments

- months:

  the months.

- dest_dir:

  the folder of the files.

- urls:

  optional `data.table` with `month` and `url` (as from
  [`ismi_pk_review_urls()`](https://myaseen208.com/ismi/reference/ismi_pk_review_urls.md)).

- quiet:

  suppress progress messages.

## Value

A `data.table`: `month`, `file` (`NA` when no address worked), `url`.

## Examples

``` r
# \donttest{
if (curl::has_internet()) {
  got <-
    ismi_pk_download(
        months   = ismi_months("2024-01-01", n = 2)
      , dest_dir = tempdir()
      , urls     = NULL
      , quiet    = TRUE
      )
}
# }
```
