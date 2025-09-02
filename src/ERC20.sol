// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./IERC20.sol";

contract ERC20 is IERC20 {
    string public name;
    string public symbol;
    uint8 public decimalsToUse;
    uint256 private _totalSupply;
    mapping(address => uint256) private _balance;
    mapping(address => mapping(address => uint256)) private _allowance;

    constructor(string memory _name, string memory _symbol, uint8 _decimals) {
        name = _name;
        symbol = _symbol;
        decimalsToUse = _decimals;
    }

    function decimals() public view returns (uint8) {
        return decimalsToUse;
    }

    function totalSupply() external view override returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) external view override returns (uint256) {
        return _balance[account];
    }

    function transfer(address recipient, uint256 amount) external override returns (bool) {
        require(_balance[msg.sender] >= amount, "ERC20: transfer amount exceeds balance");
        _balance[msg.sender] -= amount;
        _balance[recipient] += amount;
        return true;
    }

    function allowance(address owner, address spender) external view override returns (uint256) {
        return _allowance[owner][spender];
    }

    function approve(address spender, uint256 amount) external override returns (bool) {
        _allowance[msg.sender][spender] = amount;
        return true;
    }

    function transferFrom(address sender, address recipient, uint256 amount) external override returns (bool) {
        require(_balance[sender] >= amount, "ERC20: transfer amount exceeds balance");
        uint256 allowed = _allowance[sender][msg.sender];
        require(allowed >= amount, "ERC20: transfer amount exceeds allowance");
        _allowance[sender][msg.sender] = allowed - amount;
        _balance[sender] -= amount;
        _balance[recipient] += amount;
        return true;
    }

    // helper for tests
    function _mint(address to, uint256 amount) internal {
        _totalSupply += amount;
        _balance[to] += amount;
    }
}
