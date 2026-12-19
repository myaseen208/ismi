leaf <- function(Tn, l = 100) l * exp(cumsum(rnorm(Tn, 0, .01)))

test_that("hierarchy inference handles BEA quirks", {
  set.seed(2)
  Tn <- 400
  st <- leaf(Tn, 700)
  ld <- leaf(Tn, 90)
  t155 <- st + ld
  st_e <- st
  ld_e <- ld
  st_e[64:Tn] <- NA
  ld_e[64:Tn] <- NA  # discontinued
  comb <- t155
  comb[1:63] <- NA  # replacement
  mob <- leaf(Tn, 15)
  rent <- mob + t155
  own <- leaf(Tn, 2600)
  housing <- rent + own
  dom <- leaf(Tn, 300)
  fo <- leaf(Tn, 77)
  lt <- dom + fo
  dom[1:100] <- NA
  fo[1:100] <- NA  # late start
  nt <- leaf(Tn, 12)
  mg <- leaf(Tn, 36)
  er <- -leaf(Tn, 2)
  ua <- nt + mg + er  # negative part
  go <- leaf(Tn, 400)
  rc <- leaf(Tn, 150)
  npish <- go - rc  # "Less:" line
  goods <- lt + ua
  serv <- housing + npish
  V <- rbind(goods + serv, goods, lt, dom, fo, ua, nt, mg, er, serv, housing, rent, mob,
             t155, st_e, ld_e, comb, own, npish, go, rc, 0.3 * goods)
  d <- c("PCE", "Goods", "LT", "LTdom", "LTfor", "Used", "Net", "Margin", "EmpReimb",
         "Services", "Housing", "Rent", "Mobile", "Tenant", "Stat", "Landlord", "Combined",
         "Owner", "NPISH", "Gross output", "Less: Receipts", "Addenda")
  tr <- ismi_infer_hierarchy(round(V), d)
  expect_equal(tr$parent, c(NA, 1, 2, 3, 3, 2, 6, 6, 6, 1, 10, 11, 12, 12, 14, 14, 14,
                            11, 10, 19, 19, NA))
  expect_false(tr$in_tree[22])
  s <- ismi_select_level(tr, level = 3, transparent = NULL)
  expect_equal(s$label[s$selected], c("LTdom", "LTfor", "Net", "Margin", "EmpReimb",
                                     "Rent", "Owner", "Gross output", "Less: Receipts"))
})
