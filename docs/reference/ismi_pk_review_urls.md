# Addresses of the PBS monthly reviews on price indices

The Pakistan Bureau of Statistics publishes, for every month, a *Monthly
Review on Price Indices* whose annexes give the CPI index of every
commodity with its basket weight: Annexure A for the urban CPI (94
commodities, base 2015-16) and Annexure B for the rural CPI (89). Each
review gives the index of the current month, the previous month and the
same month a year earlier, so consecutive reviews overlap. The file
names have changed over the years; `ismi_pk_review_urls()` lists the
candidate addresses for each month, in the order
[`ismi_pk_download`](https://myaseen208.com/ismi/reference/ismi_pk_download.md)
tries them. Give your own addresses to `ismi_pk_download(urls = )` when
the site changes again.

## Usage

``` r
ismi_pk_review_urls(months)
```

## Arguments

- months:

  the months (dates).

## Value

A `data.table`: `month`, `url` (several rows per month, in order of
preference).

## Examples

``` r
ismi_pk_review_urls(
    months = ismi_months("2024-01-01", n = 2)
  )
#>          month
#>         <Date>
#>  1: 2024-01-01
#>  2: 2024-01-01
#>  3: 2024-01-01
#>  4: 2024-01-01
#>  5: 2024-01-01
#>  6: 2024-01-01
#>  7: 2024-01-01
#>  8: 2024-02-01
#>  9: 2024-02-01
#> 10: 2024-02-01
#> 11: 2024-02-01
#> 12: 2024-02-01
#> 13: 2024-02-01
#> 14: 2024-02-01
#>                                                                                                                      url
#>                                                                                                                   <char>
#>  1:                                    https://www.pbs.gov.pk/wp-content/uploads/2020/07/Monthly-Review-January-2024.pdf
#>  2:                                   https://www.pbs.gov.pk/wp-content/uploads/2020/07/Monthly-Review-January-2024.docx
#>  3:            https://www.pbs.gov.pk/sites/default/files/price_statistics/cpi/Monthly%20Review%20January%2C%202024.docx
#>  4:             https://www.pbs.gov.pk/sites/default/files/price_statistics/cpi/Monthly%20Review%20January%2C%202024.pdf
#>  5:                          https://www.pbs.gov.pk/sites/default/files/price_statistics/cpi/CPI_Review_January_2024.pdf
#>  6:                          https://www.pbs.gov.pk/sites/default/files/price_statistics/cpi/cpi_review_january_2024.pdf
#>  7:  https://www.pbs.gov.pk/sites/default/files//price_statistics/monthly_price_indices/2024/cpi_review_january_2024.pdf
#>  8:                                   https://www.pbs.gov.pk/wp-content/uploads/2020/07/Monthly-Review-February-2024.pdf
#>  9:                                  https://www.pbs.gov.pk/wp-content/uploads/2020/07/Monthly-Review-February-2024.docx
#> 10:           https://www.pbs.gov.pk/sites/default/files/price_statistics/cpi/Monthly%20Review%20February%2C%202024.docx
#> 11:            https://www.pbs.gov.pk/sites/default/files/price_statistics/cpi/Monthly%20Review%20February%2C%202024.pdf
#> 12:                         https://www.pbs.gov.pk/sites/default/files/price_statistics/cpi/CPI_Review_February_2024.pdf
#> 13:                         https://www.pbs.gov.pk/sites/default/files/price_statistics/cpi/cpi_review_february_2024.pdf
#> 14: https://www.pbs.gov.pk/sites/default/files//price_statistics/monthly_price_indices/2024/cpi_review_february_2024.pdf
```
