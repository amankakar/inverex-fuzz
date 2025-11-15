// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {BaseTargetFunctions} from "@chimera/BaseTargetFunctions.sol";
import {BeforeAfter} from "../BeforeAfter.sol";
import {Properties} from "../Properties.sol";
// Chimera deps
import {vm} from "@chimera/Hevm.sol";
import{MockMarket} from "../Setup.sol";
// Helpers
import {Panic} from "@recon/Panic.sol";

import "src/FiRMSlashingModule.sol";

abstract contract FiRMSlashingModuleTargets is
    BaseTargetFunctions,
    Properties
{
    /// CUSTOM TARGET FUNCTIONS - Add your own target functions here ///


    /// AUTO GENERATED TARGET FUNCTIONS - WARNING: DO NOT DELETE OR MODIFY THIS LINE ///

    function fiRMSlashingModule_acceptGov() public asActor {
        fiRMSlashingModule.acceptGov();
    }

    function fiRMSlashingModule_allowMarket(address market) public asActor {
        fiRMSlashingModule.allowMarket(market);
        vm.warp(block.timestamp + fiRMSlashingModule.activationDelay() + 1);
    }

    // function fiRMSlashingModule_disallowMarket(address market) public asActor {
    //     fiRMSlashingModule.disallowMarket(market);
    // }

    // function fiRMSlashingModule_setActivationDelay(uint256 _activationDelay) public asActor {
    //     fiRMSlashingModule.setActivationDelay(_activationDelay);
    // }

    function fiRMSlashingModule_setGuardian(address _guardian) public asActor {
        fiRMSlashingModule.setGuardian(_guardian);
    }

    function fiRMSlashingModule_setMaxCollateralValue(uint256 _maxCollateralValue) public asActor {
        _maxCollateralValue = between(_maxCollateralValue , 200e18 , 100000e18);
        fiRMSlashingModule.setMaxCollateralValue(_maxCollateralValue);
    }

    function fiRMSlashingModule_setMinDebt(uint256 _minDebt) public asAdmin {
        _minDebt = between(_minDebt , 1e18 , 50e18);
        fiRMSlashingModule.setMinDebt(_minDebt);
    }

    function fiRMSlashingModule_setPendingGov(address _pendingGov) public asActor {
        fiRMSlashingModule.setPendingGov(_pendingGov);
    }

    function fiRMSlashingModule_slash( uint256 collateral , uint256 debt , address borrower) public asActor updateGhosts {
        collateral = between(collateral , 1e18 , 1000e18);
        debt = between(debt , collateral+50e18 , collateral+200e18);
        MockMarket(_before.market).setCollateral(borrower, collateral);
        MockMarket(_before.market).setDebt(borrower, debt);
        uint collateralValue = MockMarket(_before.market).getCollateralValue(borrower);
        uint maxCollateralValue = fiRMSlashingModule.maxCollateralValue();
        if(collateralValue > maxCollateralValue){
            collateralValue = collateralValue - maxCollateralValue;
            uint adjustedCollateral = (collateralValue * 1e18) / _before.collateralPrice;
            MockMarket(_before.market).setCollateral(borrower, adjustedCollateral);
        }
        uint256 value0;
        try fiRMSlashingModule.slash(_before.market, borrower) returns (uint256 tempValue0) {
            gt(tempValue0 , 0 , "zero value slashed");            
        } catch {
            t(false, "fiRMSlashingModule_slash");
        }
    }

}