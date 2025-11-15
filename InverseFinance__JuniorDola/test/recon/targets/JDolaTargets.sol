// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {BaseTargetFunctions} from "@chimera/BaseTargetFunctions.sol";
import {BeforeAfter} from "../BeforeAfter.sol";
import {Properties} from "../Properties.sol";
// Chimera deps
import {vm} from "@chimera/Hevm.sol";
import {MintableERC20} from "../Setup.sol";

// Helpers
import {Panic} from "@recon/Panic.sol";

import "src/jDola.sol";

abstract contract JDolaTargets is
    BaseTargetFunctions,
    Properties
{
    /// CUSTOM TARGET FUNCTIONS - Add your own target functions here ///


    /// AUTO GENERATED TARGET FUNCTIONS - WARNING: DO NOT DELETE OR MODIFY THIS LINE ///

    function jDola_acceptGov() public asActor {
        jDola.acceptGov();
    }

    function jDola_approve(address spender, uint256 amount) public asActor {
        jDola.approve(spender, amount);
    }

    function jDola_buyDbr(uint256 exactDolaIn, uint256 exactDbrOut) public asActor {
        address user = msg.sender;
        uint256 balanceBefore = MintableERC20(dola).balanceOf(user);
        uint256 balanceBeforeBdr = MintableERC20(dbr).balanceOf(user);
        MintableERC20(dola).approve(address(jDola) , type(uint256).max);
        if(MintableERC20(dola).balanceOf(user) < exactDolaIn){
            MintableERC20(dola).mint(user , exactDolaIn + 1000e18);
            balanceBefore = MintableERC20(dola).balanceOf(user);
        }
        vm.prank(user);
        try jDola.buyDbr(exactDolaIn, exactDbrOut, user){
        uint256 balanceAfter = MintableERC20(dola).balanceOf(user);
        uint256 balanceAfterBdr = MintableERC20(dbr).balanceOf(user);
        eq(balanceBefore - balanceAfter , exactDolaIn , "Dola amount incorrect after buyDbr");
        eq(balanceAfterBdr - balanceBeforeBdr , exactDbrOut , "Dola amount incorrect after buyDbr");

        } catch{
            t(false, "buyDbr failed");
        }

    }

    function jDola_deposit(uint256 assets) public asActor {
        jDola.deposit(assets, msg.sender);
    }

    function jDola_donate(uint256 amount) public asActor {
        jDola.donate(amount);
    }

    function jDola_initialize(uint256 _dbrReserve, uint256 _dolaReserve) public asActor {
        jDola.initialize(_dbrReserve, _dolaReserve);
    }

    function jDola_mint(uint256 shares, address receiver) public asActor mintShares(msg.sender) {
        jDola.mint(shares, msg.sender);
    }

    function jDola_permit(address owner, address spender, uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s) public asActor {
        jDola.permit(owner, spender, value, deadline, v, r, s);
    }

    function jDola_redeem(uint256 shares, address receiver, address owner) public asWithdrawEscrow {
        jDola.redeem(shares, receiver, owner);
    }

    function jDola_setDbrReserve(uint256 _dbrReserve) public asAdmin {
        jDola.setDbrReserve(_dbrReserve);
    }

    function jDola_setDolaReserve(uint256 _dolaReserve) public asAdmin {
        jDola.setDolaReserve(_dolaReserve);
    }

    function jDola_setMaxYearlyRewardBudget(uint256 _max) public asAdmin {
        jDola.setMaxYearlyRewardBudget(_max);
    }

    function jDola_setOperator(address _operator) public asActor {
        jDola.setOperator(_operator);
    }

    function jDola_setPendingGov(address _gov) public asAdmin {
        jDola.setPendingGov(_gov);
    }

    // function jDola_setSlashingModule(address slashingModule, bool isSlashingModule) public asAdmin {
    //     jDola.setSlashingModule(slashingModule, isSlashingModule);
    // }

    function jDola_setYearlyRewardBudget(uint256 _yearlyRewardBudget) public asAdmin {
        jDola.setYearlyRewardBudget(_yearlyRewardBudget);
    }

    // function jDola_slash(uint256 amount) public asAdmin {
    //     jDola.slash(amount);
    // }

    function jDola_sweep(address token, uint256 amount, address to) public asAdmin {
        jDola.sweep(token, amount, to);
    }

    // function jDola_transfer(address to, uint256 amount) public asActor {
    //     jDola.transfer(to, amount);
    // }

    function jDola_transferFrom(address from, address to, uint256 amount) public asActor {
        jDola.transferFrom(from, to, amount);
    }

    function jDola_withdraw(uint256 assets, address receiver, address owner) public asWithdrawEscrow {
        jDola.withdraw(assets, receiver, owner);
    }
}