// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

// Chimera deps
import {BaseSetup} from "@chimera/BaseSetup.sol";
import {vm} from "@chimera/Hevm.sol";

// Managers
import {ActorManager} from "@recon/ActorManager.sol";
import {AssetManager} from "@recon/AssetManager.sol";

// Helpers
import {Utils} from "@recon/Utils.sol";

// Your deps
import {
    LinearInterpolationDelayModel
} from "src/LinearInterpolationDelayModel.sol";
import {WithdrawalEscrow, IWithdrawDelayModel} from "src/WithdrawalEscrow.sol";
import {FiRMSlashingModule} from "src/FiRMSlashingModule.sol";
import {JDola} from "src/jDola.sol";
import {ERC20} from "solmate/tokens/ERC4626.sol";

abstract contract Setup is BaseSetup, ActorManager, AssetManager, Utils {
    FiRMSlashingModule fiRMSlashingModule;
    LinearInterpolationDelayModel linearInterpolationDelayModel;
    WithdrawalEscrow withdrawalEscrow;
    IWithdrawDelayModel withdrawDelayModel;
    JDola jDola;

    MintableERC20 dola;
    MockDbr dbr;
    MockMarket market;
    address gov = address(0xB0B);
    address operator = address(0xC0C);
    address user = address(0xD0D);
    address user2 = address(0xE0E);
    address user3 = address(0xF0F);
    address user4 = address(0xABAB);
    uint public constant MAX_WITHDRAW_DELAY = 60 days;

    /// === Setup === ///
    /// This contains all calls to be performed in the tester constructor, both for Echidna and Foundry
    function setup() internal virtual override {
        _addActor(address(gov));
        _addActor(address(operator));
        _addActor(address(user));
        _addActor(address(user2));
        _addActor(address(user3));
        _addActor(address(user4));

        linearInterpolationDelayModel = new LinearInterpolationDelayModel(
            1 days,
            30 days,
            5000,
            gov
        ); // TODO: Add parameters here
        withdrawalEscrow = new WithdrawalEscrow(
            gov,
            address(IWithdrawDelayModel(address(linearInterpolationDelayModel)))
        ); // TODO: Add parameters here

        dola = new MintableERC20("test DOLA", "DOLA");
        dbr = new MockDbr();
        jDola = new JDola(
            gov,
            operator,
            address(withdrawalEscrow),
            address(dbr),
            dola,
            "testJDOLA",
            "TJD"
        );
        fiRMSlashingModule = new FiRMSlashingModule(
            address(jDola),
            address(dbr),
            address(dola),
            gov
        );
        vm.prank(gov);
        withdrawalEscrow.initialize(address(jDola));
        vm.prank(gov);
        withdrawalEscrow.setWithdrawFee(75);
        market = new MockMarket(address(dbr), address(dola));
        vm.prank(gov);
        fiRMSlashingModule.allowMarket(address(market));
        market.setCollateralPrice(1e18); // 1 DOLA = 1 USD
        vm.prank(gov);
        dbr.setMarket(address(market), true);
        vm.prank(gov);
        jDola.setSlashingModule(address(fiRMSlashingModule), true);
        vm.warp(block.timestamp + 21 days);
        vm.prank(gov);
        jDola.initialize(100000e18, 1_000_000e18);
        vm.prank(gov);
        jDola.setMaxYearlyRewardBudget(500000e18);
        vm.prank(operator);
        jDola.setYearlyRewardBudget(50000e18);

        dola.mint(address(jDola), 1_000_000e18);
        dola.mint(address(user), 10_000e18);
        dola.mint(address(user2), 10_000e18);
        dola.mint(address(user3), 10_000e18);
        dola.mint(address(user4), 10_000e18);
    }

    /// === MODIFIERS === ///
    /// Prank admin and actor

    modifier asAdmin() {
        vm.prank(address(gov));
        _;
    }

    modifier asActor() {
        vm.prank(address(_getActor()));
        _;
    }

    modifier asWithdrawEscrow() {
        vm.prank(address(withdrawalEscrow));
        _;
    }
}

contract MockMarket {
    MintableERC20 public dbr;
    MintableERC20 public dola;
    mapping(address => uint) public debts;
    mapping(address => uint) public collateral;
    uint public collateralPrice;

    constructor(address _dbr, address _dola) {
        dbr = MintableERC20(_dbr);
        dola = MintableERC20(_dola);
    }

    function setDebt(address borrower, uint amount) external {
        debts[borrower] = amount;
    }

    function setCollateral(address borrower, uint amount) external {
        collateral[borrower] = amount;
    }

    function setCollateralPrice(uint price) external {
        collateralPrice = price;
    }

    function getCollateralValue(address borrower) external view returns (uint) {
        return (collateral[borrower] * collateralPrice) / 1e18;
    }

    function repay(address borrower, uint amount) external {
        dola.transferFrom(msg.sender, address(this), amount);
        debts[borrower] -= amount;
    }
}

contract MintableERC20 is ERC20 {
    constructor(string memory name, string memory sym) ERC20(name, sym, 18) {}

    function mint(address to, uint amount) external {
        _mint(to, amount);
    }
}

contract MockDbr is MintableERC20 {
    constructor() MintableERC20("test DBR", "DBR") {}

    mapping(address => bool) public markets;

    function setMarket(address market, bool isMarket) external {
        markets[market] = isMarket;
    }
}
