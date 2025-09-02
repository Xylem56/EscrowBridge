// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/EscrowWithArbitrator.sol";
import "../src/MockUSDT.sol";

contract EscrowWithArbitratorTest is Test {
    EscrowWithArbitrator escrow;
    MockUSDT usdt;

    address buyer;
    address seller;
    address arbitrator;

    uint256 amount;
    uint256 duration;

    function setUp() public {
        buyer = makeAddr("buyer");
        seller = makeAddr("seller");
        arbitrator = makeAddr("arbitrator");

        amount = 1000 * 1e6; // 1000 USDT (6 decimals)
        duration = 7 days;

        // deploy mock USDT and mint to buyer
        usdt = new MockUSDT();
        usdt.mint(buyer, amount);

        // deploy escrow contract (factory)
        escrow = new EscrowWithArbitrator();
    }

    function testBuyerCreateAndDepositERC20() public {
        // buyer approves escrow contract to pull tokens
        vm.startPrank(buyer);
        usdt.approve(address(escrow), amount);

        // create escrow (this will transfer tokens from buyer to contract)
        uint256 id = escrow.createEscrow(seller, arbitrator, address(usdt), amount, duration);
        vm.stopPrank();

        // contract should hold the tokens now
        assertEq(usdt.balanceOf(address(escrow)), amount);

        // stored escrow values check
        (address b, address s, address arb, IERC20 token, uint256 a, uint256 dl, , , ) = escrow.escrows(id);
        assertEq(b, buyer);
        assertEq(s, seller);
        assertEq(address(token), address(usdt));
        assertEq(a, amount);
    }

    function testReleaseFundsByBuyer() public {
        vm.startPrank(buyer);
        usdt.approve(address(escrow), amount);
        uint256 id = escrow.createEscrow(seller, arbitrator, address(usdt), amount, duration);
        // buyer releases funds to seller
        escrow.releaseFunds(id);
        vm.stopPrank();

        // seller receives tokens
        assertEq(usdt.balanceOf(seller), amount);
    }

    function testRefundByArbiter() public {
        vm.startPrank(buyer);
        usdt.approve(address(escrow), amount);
        uint256 id = escrow.createEscrow(seller, arbitrator, address(usdt), amount, duration);
        vm.stopPrank();

        // arbitrator refunds buyer
        vm.prank(arbitrator);
        escrow.refundBuyer(id);

        assertEq(usdt.balanceOf(buyer), amount);
    }

    function testApproveByArbiter() public {
        vm.startPrank(buyer);
        usdt.approve(address(escrow), amount);
        uint256 id = escrow.createEscrow(seller, arbitrator, address(usdt), amount, duration);
        vm.stopPrank();

        // arbitrator approves seller
        vm.prank(arbitrator);
        escrow.approveSeller(id);

        assertEq(usdt.balanceOf(seller), amount);
    }
}
