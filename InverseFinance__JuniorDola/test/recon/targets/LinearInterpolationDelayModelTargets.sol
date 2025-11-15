// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {BaseTargetFunctions} from "@chimera/BaseTargetFunctions.sol";
import {BeforeAfter} from "../BeforeAfter.sol";
import {Properties} from "../Properties.sol";
// Chimera deps
import {vm} from "@chimera/Hevm.sol";

// Helpers
import {Panic} from "@recon/Panic.sol";

import "src/LinearInterpolationDelayModel.sol";

abstract contract LinearInterpolationDelayModelTargets is
    BaseTargetFunctions,
    Properties
{
    /// CUSTOM TARGET FUNCTIONS - Add your own target functions here ///


    /// AUTO GENERATED TARGET FUNCTIONS - WARNING: DO NOT DELETE OR MODIFY THIS LINE ///

    function linearInterpolationDelayModel_acceptGov() public asActor {
        linearInterpolationDelayModel.acceptGov();
    }

    function linearInterpolationDelayModel_setMaxDelay(uint96 _maxDelay) public asActor {
        linearInterpolationDelayModel.setMaxDelay(_maxDelay);
    }

    function linearInterpolationDelayModel_setMaxDelayThresholdBps(uint16 _maxDelayThresholdBps) public asActor {
        linearInterpolationDelayModel.setMaxDelayThresholdBps(_maxDelayThresholdBps);
    }

    function linearInterpolationDelayModel_setMinDelay(uint96 _minDelay) public asActor {
        linearInterpolationDelayModel.setMinDelay(_minDelay);
    }

    function linearInterpolationDelayModel_setPendingGov(address _gov) public asActor {
        linearInterpolationDelayModel.setPendingGov(_gov);
    }
}