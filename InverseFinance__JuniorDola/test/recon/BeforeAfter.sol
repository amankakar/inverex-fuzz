// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {Setup , MintableERC20} from "./Setup.sol";

// ghost variables for tracking state variable values before and after function calls
abstract contract BeforeAfter is Setup {
    struct withdrawRequests {
        uint256 amount;
        uint256 readyTime;
    }
    struct Vars {
        uint256 collateralPrice;
        bool collateralPrice_Decreased;
        address market;
        mapping(address user => withdrawRequests) withdrawalRequests;
        mapping(address user => uint256 shares) userShares;
        uint256 __ignore__;
    }

    Vars internal _before;
    Vars internal _after;

    modifier updateGhosts {
        __before();
        _;
        __after();
    }

    function __before() internal {
        // _before.__ignore__ = jDola.someStateVariable();
        uint256 collateralPrice = market.collateralPrice();
        market.setCollateralPrice(collateralPrice/2);
        _before.collateralPrice = collateralPrice;
        _before.collateralPrice_Decreased = true;
        _before.market = address(market);
    }

    function __after() internal {
        uint256 collateralPrice = _before.collateralPrice;
        market.setCollateralPrice(collateralPrice);
        _before.collateralPrice_Decreased = false;
    }

    modifier withdrawRequest(address user , uint256 newAmount) {
        
        _;
        __withdrawRequest(user  , newAmount);
    }
    function __withdrawRequest(address user  , uint256 newAmount) internal {
        (uint256 readyTime,) = withdrawalEscrow.exitWindows(user);
        withdrawRequests storage req = _before.withdrawalRequests[user];
        req.amount += newAmount;
        req.readyTime = readyTime;
        _before.userShares[user] -= newAmount;

    }

    modifier mintShares(address user) {   
        _;
        __mintShares(user);
    }
    function __mintShares(address user) internal {
        uint256 shareBalance = jDola.balanceOf(user);
        _before.userShares[user] += shareBalance;
    }

    function mintTokens(address token , address to , uint256 amount) external {
        MintableERC20(token).mint(to , amount);
        _before.userShares[to] += amount;


    }
}