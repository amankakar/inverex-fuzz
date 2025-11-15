// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {Asserts} from "@chimera/Asserts.sol";
import {BeforeAfter} from "./BeforeAfter.sol";

abstract contract Properties is BeforeAfter, Asserts {



    function prop_jDola_collateralPrice_nonNegative() public updateGhosts {
        gt(market.collateralPrice(),0, "jDola: collateral price negative");
    }

    // function prop_jDola_collateralPrice_stableUnderNoActions() public updateGhosts {
    //     eq(market.collateralPrice() ,_before.collateralPrice,"jDola: collateral price changed without actions");

    // }


    function prop_never_slash() public updateGhosts {
        t(market.collateralPrice() !=_before.collateralPrice,"jDola: collateral price did not change after price update");
    }

}