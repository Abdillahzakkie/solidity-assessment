/// SPDX-License-Identifier: MIT
pragma solidity 0.7.0;

import "./IERC20.sol";
import "./IMintableToken.sol";
import "./IDividends.sol";
import "./SafeMath.sol";

import "./Helper.sol";

contract Token is IERC20, IMintableToken, IDividends {
  // ------------------------------------------ //
  // ----- BEGIN: DO NOT EDIT THIS SECTION ---- //
  // ------------------------------------------ //
  using SafeMath for uint256;
  uint256 public totalSupply;
  uint256 public decimals = 18;
  string public name = "Test token";
  string public symbol = "TEST";
  mapping (address => uint256) public balanceOf;
  // ------------------------------------------ //
  // ----- END: DO NOT EDIT THIS SECTION ------ //  
  // ------------------------------------------ //

  using Helper for Helper.Data;
  Helper.Data private data;

  // IERC20

  function allowance(address owner, address spender) external view override returns (uint256) {
    return data.allowance[owner][spender];
  }

  function transfer(address to, uint256 value) external override returns (bool) {
    data._moveTokens(balanceOf, msg.sender, to, value);
    return true;
  }

  function approve(address spender, uint256 value) external override returns (bool) {
    data.allowance[msg.sender][spender] = value;
    return true;
  }

  function transferFrom(address from, address to, uint256 value) external override returns (bool) {
    data.allowance[from][msg.sender] =
    data.allowance[from][msg.sender].sub(value, "Token: insufficient allowance");
    data._moveTokens(balanceOf, from, to, value);
    return true;
  }

  // IMintableToken

  function mint() external payable override {
    require(msg.value > 0, "Token: no ETH supplied");
    balanceOf[msg.sender] = balanceOf[msg.sender].add(msg.value);
    totalSupply = totalSupply.add(msg.value);
    data._addHolder(msg.sender);
  }

  function burn(address payable dest) external override {
    uint256 bal = balanceOf[msg.sender];
    balanceOf[msg.sender] = 0;
    totalSupply = totalSupply.sub(bal);
    data._removeHolder(msg.sender);
    Helper._sendETH(dest, bal);
  }

  // IDividends

  function getNumTokenHolders() external view override returns (uint256) {
    return data.holders.length;
  }

  function getTokenHolder(uint256 index) external view override returns (address) {
    if (index == 0 || index > data.holders.length) return address(0);
    return data.holders[index - 1];
  }

  function recordDividend() external payable override {
    require(msg.value > 0, "Token: no ETH supplied");
    require(totalSupply > 0, "Token: no token holders");
    data._distribute(balanceOf, totalSupply, msg.value);
  }

  function getWithdrawableDividend(address payee) external view override returns (uint256) {
    return data.withdrawableDividend[payee];
  }

  function withdrawDividend(address payable dest) external override {
    uint256 amount = data.withdrawableDividend[msg.sender];
    data.withdrawableDividend[msg.sender] = 0;
    Helper._sendETH(dest, amount);
  }
}