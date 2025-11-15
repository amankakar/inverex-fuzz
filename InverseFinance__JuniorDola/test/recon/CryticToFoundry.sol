// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {FoundryAsserts} from "@chimera/FoundryAsserts.sol";

import "forge-std/console2.sol";

import {Test} from "forge-std/Test.sol";
import {TargetFunctions} from "./TargetFunctions.sol";


// forge test --match-contract CryticToFoundry -vv
contract CryticToFoundry is Test, TargetFunctions, FoundryAsserts {
    function setUp() public {
        setup();

        targetContract(address(this));
    }

    // forge test --match-test test_crytic -vvv
    function test_crytic() public {
        // TODO: add failing property tests here for debugging
    }




    // forge test --match-test test_jDola_buyDbr_a7ig -vvv
    function test_jDola_buyDbr_a7ig() public {
    
        jDola_buyDbr(0,1);
    
    }

// forge test --match-test test_withdrawalEscrow_completeWithdraw_50r3 -vvv
    function test_withdrawalEscrow_completeWithdraw_50r3() public {
    
        withdrawalEscrow_queueWithdrawal(0,0);
    
        jDola_redeem(1,0x0000000000000000000000000000000000000000,0x2e234DAe75C793f67A35089C9d99245E1C58470b);
    
        withdrawalEscrow_completeWithdraw();
    
    }

// forge test --match-test test_fiRMSlashingModule_slash_f19y -vvv
    function test_fiRMSlashingModule_slash_f19y() public {
    
        withdrawalEscrow_completeWithdraw();
    
        fiRMSlashingModule_slash(0,0,0x0000000000000000000000000000000000000000);
    
    }

// forge test --match-test test_withdrawalEscrow_queueWithdrawal_t8ay -vvv
    function test_withdrawalEscrow_queueWithdrawal_t8ay() public {
    
        withdrawalEscrow_queueWithdrawal(172433356505170568116,0);
    
    }
}