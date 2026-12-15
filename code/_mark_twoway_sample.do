capture program drop mark_twoway_sample
program define mark_twoway_sample
    version 18.0
    syntax varlist(min=1 numeric) [if], GENerate(name)

    marksample touse, novarlist
    tempvar n_missing n_country n_year remove

    egen `n_missing' = rowmiss(`varlist')
    generate byte `generate' = `touse' & (`n_missing' == 0)

    * Iteratively remove country and year singleton observations.
    while 1 {
        bysort country_id: egen long `n_country' = total(`generate')
        bysort year: egen long `n_year' = total(`generate')
        generate byte `remove' = `generate' & ///
            (`n_country' < 2 | `n_year' < 2)

        quietly count if `remove'
        local n_remove = r(N)

        if `n_remove' == 0 {
            drop `n_country' `n_year' `remove'
            continue, break
        }

        replace `generate' = 0 if `remove'
        drop `n_country' `n_year' `remove'
    }

    drop `n_missing'
end
