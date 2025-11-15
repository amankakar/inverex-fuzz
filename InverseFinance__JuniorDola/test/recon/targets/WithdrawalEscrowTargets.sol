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

import "src/WithdrawalEscrow.sol";

abstract contract WithdrawalEscrowTargets is
    BaseTargetFunctions,
    Properties
{
    /// CUSTOM TARGET FUNCTIONS - Add your own target functions here ///


    /// AUTO GENERATED TARGET FUNCTIONS - WARNING: DO NOT DELETE OR MODIFY THIS LINE ///

    function withdrawalEscrow_acceptGov() public asActor {
        withdrawalEscrow.acceptGov();
    }

    function withdrawalEscrow_cancelWithdrawal() public asActor {
        withdrawalEscrow.cancelWithdrawal();
    }

    function withdrawalEscrow_completeWithdraw() public asActor {
        uint256 balanceBefore = dola.balanceOf(msg.sender);
        (uint256 readyTime,) = withdrawalEscrow.exitWindows(msg.sender);
        uint256 requestBalance = withdrawalEscrow.withdrawAmounts(msg.sender);
        vm.warp(readyTime + 1);
        // vm.prank(msg.sender);
        if (requestBalance > 0) {
            vm.prank(msg.sender);
            try withdrawalEscrow.completeWithdraw() {
            uint256 balanceAfter = dola.balanceOf(msg.sender);
            gt(balanceAfter , balanceBefore , "Balance did not increase after withdraw");
            } 
            catch {
            t(false, "completeWithdraw failed");
            }
        }
    }

    function withdrawalEscrow_getWithdrawDelay(uint256 totalSupply, uint256 totalWithdrawing, address withdrawer) public asActor {
        withdrawalEscrow.getWithdrawDelay(totalSupply, totalWithdrawing, withdrawer);
    }

    function withdrawalEscrow_initialize(address _vault) public asActor {
        withdrawalEscrow.initialize(_vault);
    }

    function withdrawalEscrow_queueWithdrawal(uint256 amount, uint256 maxWithdrawDelay) public asActor  {
        (uint256 readyTime,) = withdrawalEscrow.exitWindows(msg.sender);
        maxWithdrawDelay = between(maxWithdrawDelay , 2 days , MAX_WITHDRAW_DELAY);
        uint256 totalBal = jDola.balanceOf(msg.sender);
        if(totalBal==0){
            try this.mintTokens(address(dola) , msg.sender , 10000e18){
                vm.prank(msg.sender);
                MintableERC20(dola).approve(address(jDola) , type(uint256).max);
                vm.prank(msg.sender);
                jDola.deposit(10000e18 , msg.sender);
            }
            catch{
                t(false , "minting tokens failed");
            }
        }
        totalBal = jDola.balanceOf(msg.sender);
        amount = between(amount , 1 , totalBal);
        console.log("totalBal" , totalBal);
        vm.prank(msg.sender);
        jDola.approve(address(withdrawalEscrow) , type(uint256).max);
        vm.prank(msg.sender);
       try withdrawalEscrow.queueWithdrawal(amount, maxWithdrawDelay) {
        __withdrawRequest(msg.sender , amount);
        (uint256 readyTimeAfter,) = withdrawalEscrow.exitWindows(msg.sender);
        gte(readyTimeAfter,readyTime , "Start time can not decreased");
       }catch{
            t(false, "queueWithdrawal failed");
        }  
        
    }

    function withdrawalEscrow_setExitWindow(uint256 _exitWindow) public asAdmin {
        withdrawalEscrow.setExitWindow(_exitWindow);
    }

    function withdrawalEscrow_setGov(address _gov) public asAdmin() {
        withdrawalEscrow.setGov(_gov);
    }

    function withdrawalEscrow_setWithdrawDelayModel(address _withdrawDelayModel) public asActor {
        withdrawalEscrow.setWithdrawDelayModel(_withdrawDelayModel);
    }

    function withdrawalEscrow_setWithdrawFee(uint256 _withdrawFeeBps) public asActor {
        withdrawalEscrow.setWithdrawFee(_withdrawFeeBps);
    }
}