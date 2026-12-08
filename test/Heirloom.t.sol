// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Heirloom} from "../src/Heirloom.sol";
import {MockStock} from "../src/MockStock.sol";

contract HeirloomTest is Test {
    Heirloom internal heirloom;
    MockStock internal tNVDA;
    MockStock internal tAAPL;

    address internal owner = makeAddr("owner");
    address internal heir = makeAddr("heir");
    address internal stranger = makeAddr("stranger");

    uint64 internal constant INTERVAL = 60;
    uint64 internal constant GRACE = 30;

    function setUp() public {
        heirloom = new Heirloom();
        tNVDA = new MockStock("Test NVIDIA Stock (test token)", "tNVDA");
        tAAPL = new MockStock("Test Apple Stock (test token)", "tAAPL");
        vm.warp(1_000_000);
        vm.startPrank(owner);
        tNVDA.faucet();
        tAAPL.faucet();
        vm.stopPrank();
    }

    function _createAndFund() internal returns (uint256 vaultId) {
        vm.startPrank(owner);
        vaultId = heirloom.createVault(heir, INTERVAL, GRACE);
        tNVDA.approve(address(heirloom), type(uint256).max);
        tAAPL.approve(address(heirloom), type(uint256).max);
        heirloom.deposit(vaultId, address(tNVDA), 40 * 10 ** 8);
        heirloom.deposit(vaultId, address(tAAPL), 25 * 10 ** 8);
        vm.stopPrank();
    }

    function testCreateVault() public {
        vm.prank(owner);
        uint256 id = heirloom.createVault(heir, INTERVAL, GRACE);
        (address o, address h,, uint64 interval, uint64 grace, uint64 last,,,,) = heirloom.getVault(id);
        assertEq(o, owner);
        assertEq(h, heir);
        assertEq(interval, INTERVAL);
        assertEq(grace, GRACE);
        assertEq(last, uint64(block.timestamp));
        assertEq(heirloom.deadline(id), uint64(block.timestamp) + INTERVAL);
        assertEq(heirloom.releasableAt(id), uint64(block.timestamp) + INTERVAL + GRACE);
        assertFalse(heirloom.isReleasable(id));
        assertEq(heirloom.vaultsOfOwner(owner).length, 1);
        assertEq(heirloom.vaultsOfHeir(heir).length, 1);
    }

    function testCreateRejectsZeroHeirAndZeroInterval() public {
        vm.startPrank(owner);
        vm.expectRevert(Heirloom.ZeroAddress.selector);
        heirloom.createVault(address(0), INTERVAL, GRACE);
        vm.expectRevert(Heirloom.ZeroInterval.selector);
        heirloom.createVault(heir, 0, GRACE);
        vm.stopPrank();
    }

    function testDepositTracksTokensAndBalances() public {
        uint256 id = _createAndFund();
        assertEq(heirloom.balanceOf(id, address(tNVDA)), 40 * 10 ** 8);
        assertEq(heirloom.balanceOf(id, address(tAAPL)), 25 * 10 ** 8);
        assertEq(heirloom.vaultTokens(id).length, 2);
        assertEq(tNVDA.balanceOf(address(heirloom)), 40 * 10 ** 8);
    }

    function testDepositSecondTimeSameTokenNotDuplicated() public {
        uint256 id = _createAndFund();
        vm.prank(owner);
        heirloom.deposit(id, address(tNVDA), 10 * 10 ** 8);
        assertEq(heirloom.vaultTokens(id).length, 2);
        assertEq(heirloom.balanceOf(id, address(tNVDA)), 50 * 10 ** 8);
    }

    function testNonOwnerCannotDepositHeartbeatWithdraw() public {
        uint256 id = _createAndFund();
        vm.startPrank(stranger);
        vm.expectRevert(Heirloom.NotOwner.selector);
        heirloom.deposit(id, address(tNVDA), 1);
        vm.expectRevert(Heirloom.NotOwner.selector);
        heirloom.heartbeat(id);
        vm.expectRevert(Heirloom.NotOwner.selector);
        heirloom.withdraw(id, address(tNVDA), 1);
        vm.expectRevert(Heirloom.NotOwner.selector);
        heirloom.updateHeir(id, stranger);
        vm.expectRevert(Heirloom.NotOwner.selector);
        heirloom.closeVault(id);
        vm.stopPrank();
    }

    function testClaimTooEarlyFails() public {
        uint256 id = _createAndFund();
        vm.warp(block.timestamp + INTERVAL + GRACE - 1);
        assertFalse(heirloom.isReleasable(id));
        uint64 at = heirloom.releasableAt(id);
        vm.prank(heir);
        vm.expectRevert(abi.encodeWithSelector(Heirloom.ReleaseTooEarly.selector, at));
        heirloom.release(id);
    }

    function testAnyoneCanReleaseButFundsGoOnlyToHeir() public {
        uint256 id = _createAndFund();
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        assertTrue(heirloom.isReleasable(id));
        uint256 strangerBefore = tNVDA.balanceOf(stranger);
        vm.prank(stranger);
        heirloom.release(id);
        assertEq(tNVDA.balanceOf(heir), 40 * 10 ** 8);
        assertEq(tAAPL.balanceOf(heir), 25 * 10 ** 8);
        assertEq(tNVDA.balanceOf(stranger), strangerBefore);
    }

    function testHeirClaimsEverythingAfterGrace() public {
        uint256 id = _createAndFund();
        vm.warp(block.timestamp + INTERVAL + GRACE);
        vm.prank(heir);
        heirloom.release(id);
        assertEq(tNVDA.balanceOf(heir), 40 * 10 ** 8);
        assertEq(tAAPL.balanceOf(heir), 25 * 10 ** 8);
        assertEq(heirloom.balanceOf(id, address(tNVDA)), 0);
        assertFalse(heirloom.isReleasable(id));
    }

    function testDoubleClaimFails() public {
        uint256 id = _createAndFund();
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        vm.prank(heir);
        heirloom.release(id);
        vm.prank(heir);
        vm.expectRevert(Heirloom.AlreadyReleased.selector);
        heirloom.release(id);
    }

    function testDepositAfterClaimFails() public {
        uint256 id = _createAndFund();
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        vm.prank(heir);
        heirloom.release(id);
        vm.prank(owner);
        vm.expectRevert(Heirloom.AlreadyReleased.selector);
        heirloom.deposit(id, address(tNVDA), 1);
    }

    function testHeartbeatResetsTimer() public {
        uint256 id = _createAndFund();
        vm.warp(block.timestamp + INTERVAL - 5);
        vm.prank(owner);
        heirloom.heartbeat(id);
        vm.warp(block.timestamp + INTERVAL + GRACE - 1);
        assertFalse(heirloom.isReleasable(id));
        uint64 at = heirloom.releasableAt(id);
        vm.prank(heir);
        vm.expectRevert(abi.encodeWithSelector(Heirloom.ReleaseTooEarly.selector, at));
        heirloom.release(id);
    }

    function testHeartbeatDuringGraceRescuesVault() public {
        uint256 id = _createAndFund();
        // Past the deadline, inside the grace period.
        vm.warp(block.timestamp + INTERVAL + GRACE - 1);
        vm.prank(owner);
        heirloom.heartbeat(id);
        vm.warp(block.timestamp + GRACE + 10);
        assertFalse(heirloom.isReleasable(id));
    }

    function testOwnerWithdrawDuringGraceWorks() public {
        uint256 id = _createAndFund();
        vm.warp(block.timestamp + INTERVAL + 5);
        vm.prank(owner);
        heirloom.withdraw(id, address(tNVDA), 40 * 10 ** 8);
        assertEq(tNVDA.balanceOf(owner), 100 * 10 ** 8);
    }

    function testOwnerLockedOutOnceClaimWindowOpens() public {
        uint256 id = _createAndFund();
        vm.warp(block.timestamp + INTERVAL + GRACE);
        vm.startPrank(owner);
        vm.expectRevert(Heirloom.ReleaseWindowOpen.selector);
        heirloom.heartbeat(id);
        vm.expectRevert(Heirloom.ReleaseWindowOpen.selector);
        heirloom.withdraw(id, address(tNVDA), 1);
        vm.expectRevert(Heirloom.ReleaseWindowOpen.selector);
        heirloom.closeVault(id);
        vm.expectRevert(Heirloom.ReleaseWindowOpen.selector);
        heirloom.deposit(id, address(tNVDA), 1);
        vm.stopPrank();
        // Heir can still claim in full.
        vm.prank(heir);
        heirloom.release(id);
        assertEq(tNVDA.balanceOf(heir), 40 * 10 ** 8);
    }

    function testUpdateHeirMovesReleaseDestination() public {
        uint256 id = _createAndFund();
        address newHeir = makeAddr("newHeir");
        vm.prank(owner);
        heirloom.updateHeir(id, newHeir);
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        vm.prank(stranger);
        heirloom.release(id);
        assertEq(tNVDA.balanceOf(newHeir), 40 * 10 ** 8);
        assertEq(tNVDA.balanceOf(heir), 0);
    }

    function testCloseVaultReturnsEverythingAndBlocksClaim() public {
        uint256 id = _createAndFund();
        vm.prank(owner);
        heirloom.closeVault(id);
        assertEq(tNVDA.balanceOf(owner), 100 * 10 ** 8);
        assertEq(tAAPL.balanceOf(owner), 100 * 10 ** 8);
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        assertFalse(heirloom.isReleasable(id));
        vm.prank(heir);
        vm.expectRevert(Heirloom.AlreadyClosed.selector);
        heirloom.release(id);
    }

    function testWithdrawMoreThanBalanceFails() public {
        uint256 id = _createAndFund();
        vm.prank(owner);
        vm.expectRevert(Heirloom.InsufficientBalance.selector);
        heirloom.withdraw(id, address(tNVDA), 41 * 10 ** 8);
    }

    function testUnknownVaultFails() public {
        vm.expectRevert(Heirloom.VaultNotFound.selector);
        heirloom.getVault(999);
        vm.prank(heir);
        vm.expectRevert(Heirloom.VaultNotFound.selector);
        heirloom.release(999);
    }

    function testFaucetMintsAndCoolsDown() public {
        vm.startPrank(stranger);
        tNVDA.faucet();
        assertEq(tNVDA.balanceOf(stranger), 100 * 10 ** 8);
        vm.expectRevert();
        tNVDA.faucet();
        vm.warp(block.timestamp + 61);
        tNVDA.faucet();
        assertEq(tNVDA.balanceOf(stranger), 200 * 10 ** 8);
        vm.stopPrank();
    }

    function testTwoVaultsAreIndependent() public {
        uint256 id1 = _createAndFund();
        vm.prank(owner);
        uint256 id2 = heirloom.createVault(stranger, INTERVAL * 10, GRACE);
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        assertTrue(heirloom.isReleasable(id1));
        assertFalse(heirloom.isReleasable(id2));
        vm.prank(heir);
        heirloom.release(id1);
        assertEq(heirloom.vaultsOfOwner(owner).length, 2);
    }

    function testDefaultsAreSixMonthHeartbeatThirtyDayGrace() public {
        vm.prank(owner);
        uint256 id = heirloom.createVaultWithDefaults(heir);
        (,, , uint64 interval, uint64 grace,,,,,) = heirloom.getVault(id);
        assertEq(interval, 180 days);
        assertEq(grace, 30 days);
        assertEq(heirloom.DEFAULT_GRACE_PERIOD(), 30 days);
    }

    function testReleaseBeforeDeadlinePlusThirtyDayGraceFails() public {
        vm.startPrank(owner);
        uint256 id = heirloom.createVaultWithDefaults(heir);
        tNVDA.approve(address(heirloom), type(uint256).max);
        heirloom.deposit(id, address(tNVDA), 10 * 10 ** 8);
        vm.stopPrank();
        // Missed the 6 month deadline, 29 days into the 30 day grace: safe.
        vm.warp(block.timestamp + 180 days + 29 days);
        assertEq(heirloom.status(id), 1);
        vm.prank(stranger);
        vm.expectRevert(
            abi.encodeWithSelector(Heirloom.ReleaseTooEarly.selector, heirloom.releasableAt(id))
        );
        heirloom.release(id);
    }

    function testHeartbeatOnDay29OfGraceRescues() public {
        vm.prank(owner);
        uint256 id = heirloom.createVaultWithDefaults(heir);
        vm.warp(block.timestamp + 180 days + 29 days);
        vm.prank(owner);
        heirloom.heartbeat(id);
        vm.warp(block.timestamp + 180 days + 29 days);
        assertFalse(heirloom.isReleasable(id));
    }

    function _createGuardianVault(uint64 unlockIn) internal returns (uint256 vaultId, address guardian) {
        guardian = makeAddr("guardian");
        vm.startPrank(owner);
        vaultId = heirloom.createVaultWithGuardian(
            heir, guardian, INTERVAL, GRACE, uint64(block.timestamp) + unlockIn
        );
        tNVDA.approve(address(heirloom), type(uint256).max);
        heirloom.deposit(vaultId, address(tNVDA), 40 * 10 ** 8);
        vm.stopPrank();
    }

    function testGuardianEscrowBlocksHeirUntilApproval() public {
        (uint256 id, address guardian) = _createGuardianVault(365 days);
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        vm.prank(stranger);
        heirloom.release(id);
        // Released, but locked in escrow, not in the heir wallet yet.
        assertEq(tNVDA.balanceOf(heir), 0);
        assertEq(heirloom.escrowOf(id, address(tNVDA)), 40 * 10 ** 8);
        vm.prank(heir);
        vm.expectRevert(Heirloom.GuardianApprovalNeeded.selector);
        heirloom.withdrawEscrow(id, address(tNVDA));
        vm.prank(stranger);
        vm.expectRevert(Heirloom.NotGuardian.selector);
        heirloom.guardianApprove(id);
        vm.prank(guardian);
        heirloom.guardianApprove(id);
        vm.prank(heir);
        heirloom.withdrawEscrow(id, address(tNVDA));
        assertEq(tNVDA.balanceOf(heir), 40 * 10 ** 8);
    }

    function testGuardianEscrowFreeAfterUnlockDate() public {
        (uint256 id,) = _createGuardianVault(120);
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        vm.prank(stranger);
        heirloom.release(id);
        vm.warp(block.timestamp + 120);
        vm.prank(heir);
        heirloom.withdrawEscrow(id, address(tNVDA));
        assertEq(tNVDA.balanceOf(heir), 40 * 10 ** 8);
    }

    function testGuardianVaultReleasesDirectlyAfterUnlockDate() public {
        (uint256 id,) = _createGuardianVault(10);
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        vm.prank(stranger);
        heirloom.release(id);
        assertEq(tNVDA.balanceOf(heir), 40 * 10 ** 8);
        assertEq(heirloom.escrowOf(id, address(tNVDA)), 0);
    }

    function testStatusLifecycle() public {
        uint256 id = _createAndFund();
        assertEq(heirloom.status(id), 0);
        vm.warp(block.timestamp + INTERVAL);
        assertEq(heirloom.status(id), 1);
        vm.warp(block.timestamp + GRACE);
        assertEq(heirloom.status(id), 2);
        vm.prank(stranger);
        heirloom.release(id);
        assertEq(heirloom.status(id), 3);
    }

    function testManyTestStocksReleaseTogether() public {
        string[8] memory names = [
            "Test Meta Stock (test token)",
            "Test Alphabet Stock (test token)",
            "Test Amazon Stock (test token)",
            "Test Tesla Stock (test token)",
            "Test Microsoft Stock (test token)",
            "Test SpaceX Stock (test token)",
            "Test SanDisk Stock (test token)",
            "Test Strategy Stock (test token)"
        ];
        string[8] memory symbols = ["tMETA", "tGOOGL", "tAMZN", "tTSLA", "tMSFT", "tSPXC", "tSNDK", "tMSTR"];
        MockStock[8] memory extra;
        for (uint256 i = 0; i < 8; i++) {
            extra[i] = new MockStock(names[i], symbols[i]);
        }
        uint256 id = _createAndFund();
        vm.startPrank(owner);
        for (uint256 i = 0; i < 8; i++) {
            extra[i].faucet();
            extra[i].approve(address(heirloom), type(uint256).max);
            heirloom.deposit(id, address(extra[i]), 10 * 10 ** 8);
        }
        vm.stopPrank();
        assertEq(heirloom.vaultTokens(id).length, 10);
        vm.warp(block.timestamp + INTERVAL + GRACE + 1);
        vm.prank(stranger);
        heirloom.release(id);
        assertEq(tNVDA.balanceOf(heir), 40 * 10 ** 8);
        assertEq(tAAPL.balanceOf(heir), 25 * 10 ** 8);
        for (uint256 i = 0; i < 8; i++) {
            assertEq(extra[i].balanceOf(heir), 10 * 10 ** 8);
            assertEq(heirloom.balanceOf(id, address(extra[i])), 0);
        }
    }
}
