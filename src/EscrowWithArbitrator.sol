// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./IERC20.sol";
import "./ReentrancyGuard.sol";

contract EscrowWithArbitrator is ReentrancyGuard {
    enum EscrowStatus { Pending, Delivered, Completed, Disputed, Resolved, Cancelled }

    struct Escrow {
        address buyer;
        address seller;
        address arbiter;
        IERC20 token;       
        uint256 amount;
        uint256 deadline;
        bool isConfirmed;   
        EscrowStatus status;
        bool released;    
    }

    uint256 public escrowCount;
    mapping(uint256 => Escrow) public escrows;

    event EscrowCreated(uint256 indexed escrowId, address buyer, address seller, address token, uint256 amount, uint256 deadline);
    event Delivered(uint256 indexed escrowId);
    event Completed(uint256 indexed escrowId, address seller);
    event Disputed(uint256 indexed escrowId);
    event Resolved(uint256 indexed escrowId, address winner);
    event Cancelled(uint256 indexed escrowId, address buyer);
    event FundsReleased(uint256 indexed escrowId, address seller);

    modifier onlyBuyer(uint256 _escrowId) {
        require(msg.sender == escrows[_escrowId].buyer, "Only buyer");
        _;
    }

    modifier onlyArbiter(uint256 _escrowId) {
        require(msg.sender == escrows[_escrowId].arbiter, "Only arbiter");
        _;
    }

    /**
     * @notice Create a new escrow. This function immediately takes the funds (ETH or ERC20).
     * @param _seller recipient seller address
     * @param _arbiter address that can resolve disputes
     * @param _token address(0) for ETH, otherwise ERC20 token address
     * @param _amount amount in wei / token smallest unit
     * @param _duration seconds until timeout
     */
    function createEscrow(
        address _seller,
        address _arbiter,
        address _token,
        uint256 _amount,
        uint256 _duration
    ) external payable returns (uint256) {
        require(_seller != address(0), "seller 0");
        require(_arbiter != address(0), "arbiter 0");
        require(_amount > 0, "amount 0");
        escrowCount++;
        uint256 escrowId = escrowCount;

        Escrow storage e = escrows[escrowId];
        e.buyer = msg.sender;
        e.seller = _seller;
        e.arbiter = _arbiter;
        e.token = IERC20(_token);
        e.amount = _amount;
        e.deadline = block.timestamp + _duration;
        e.status = EscrowStatus.Pending;
        e.released = false;
        e.isConfirmed = false;

        // handle funds now: ETH or ERC20
        if (_token == address(0)) {
            // ETH path
            require(msg.value == _amount, "Incorrect ETH amount");
            e.isConfirmed = true;
        } else {
            // ERC20 path - buyer must have approved this contract
            require(msg.value == 0, "Do not send ETH");
            require(IERC20(_token).transferFrom(msg.sender, address(this), _amount), "Token transfer failed");
            e.isConfirmed = true;
        }

        emit EscrowCreated(escrowId, msg.sender, _seller, _token, _amount, e.deadline);
        return escrowId;
    }

    /// Seller marks they have delivered (optional step)
    function markDelivered(uint256 _escrowId) external {
        Escrow storage e = escrows[_escrowId];
        require(msg.sender == e.seller, "Only seller");
        require(e.status == EscrowStatus.Pending, "Not pending");
        e.status = EscrowStatus.Delivered;
        emit Delivered(_escrowId);
    }

    /// Buyer or arbiter can release funds to seller (buyer confirms delivery)
    function releaseFunds(uint256 _escrowId) external nonReentrant {
        Escrow storage e = escrows[_escrowId];
        require(msg.sender == e.buyer || msg.sender == e.arbiter, "Not authorized");
        require(!e.released, "Already released");
        require(e.isConfirmed, "Not funded");
        require(e.status == EscrowStatus.Pending || e.status == EscrowStatus.Delivered || e.status == EscrowStatus.Disputed, "Invalid status");

        e.released = true;
        e.status = EscrowStatus.Completed;
        _pay(e.seller, e.token, e.amount);

        emit FundsReleased(_escrowId, e.seller);
        emit Completed(_escrowId, e.seller);
    }

    /// Buyer can raise a dispute
    function raiseDispute(uint256 _escrowId) external onlyBuyer(_escrowId) {
        Escrow storage e = escrows[_escrowId];
        require(e.status == EscrowStatus.Pending || e.status == EscrowStatus.Delivered, "Not disputable");
        e.status = EscrowStatus.Disputed;
        emit Disputed(_escrowId);
    }

    /// Arbiter refunds buyer (arbiter resolves in favor of buyer)
    function refundBuyer(uint256 _escrowId) external onlyArbiter(_escrowId) nonReentrant {
        Escrow storage e = escrows[_escrowId];
        require(e.isConfirmed, "Not funded");
        require(!e.released, "Already released");
        e.released = true;
        e.status = EscrowStatus.Resolved;
        _pay(e.buyer, e.token, e.amount);
        emit Resolved(_escrowId, e.buyer);
    }

    /// Arbiter approves seller (arbiter resolves in favor of seller)
    function approveSeller(uint256 _escrowId) external onlyArbiter(_escrowId) nonReentrant {
        Escrow storage e = escrows[_escrowId];
        require(e.isConfirmed, "Not funded");
        require(!e.released, "Already released");
        e.released = true;
        e.status = EscrowStatus.Resolved;
        _pay(e.seller, e.token, e.amount);
        emit Resolved(_escrowId, e.seller);
    }

    /// Timeout refund: if deadline passed buyer can refund (protects buyer if seller never acts)
    function timeoutRefund(uint256 _escrowId) external nonReentrant {
        Escrow storage e = escrows[_escrowId];
        require(block.timestamp >= e.deadline, "Deadline not reached");
        require(!e.released, "Already released");
        require(e.isConfirmed, "Not funded");
        e.released = true;
        e.status = EscrowStatus.Cancelled;
        _pay(e.buyer, e.token, e.amount);
        emit Cancelled(_escrowId, e.buyer);
    }

    // Internal payment helper
    function _pay(address _to, IERC20 token, uint256 _amount) internal {
        if (address(token) == address(0)) {
            // native ETH
            (bool success, ) = _to.call{value: _amount}("");
            require(success, "ETH transfer failed");
        } else {
            require(token.transfer(_to, _amount), "Token transfer failed");
        }
    }

    // allow contract to receive ETH when needed (createEscrow handles msg.value)
    receive() external payable {}
}



// @Olasupo Ayo