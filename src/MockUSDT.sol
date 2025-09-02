// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./ERC20.sol";

contract MockUSDT is ERC20 {
    constructor() ERC20("Mock Tether", "mUSDT", 6) {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}
