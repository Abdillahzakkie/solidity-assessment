/// SPDX-License-Identifier: MIT
pragma solidity 0.7.0;

import "./SafeMath.sol";

library Helper {
  using SafeMath for uint256;

  struct Data {
    mapping (address => mapping (address => uint256)) allowance;
    
    mapping (address => uint256) withdrawableDividend;
    
    address[] holders;
    mapping (address => uint256) holderIndex;
  }

  function _addHolder(Data storage self, address account) internal {
    if (self.holderIndex[account] == 0) {
      self.holders.push(account);
      self.holderIndex[account] = self.holders.length;
    }
  }

  function _removeHolder(Data storage self, address account) internal {
    uint256 idx = self.holderIndex[account];
    if (idx != 0) {
      address lastHolder = self.holders[self.holders.length - 1];
      self.holders[idx - 1] = lastHolder;
      self.holderIndex[lastHolder] = idx;
      self.holders.pop();
      self.holderIndex[account] = 0;
    }
  }

  function _moveTokens(
    Data storage self,
    mapping (address => uint256) storage balanceOf,
    address from,
    address to,
    uint256 value
  ) internal {
    balanceOf[from] = balanceOf[from].sub(value, "Token: insufficient balance");
    balanceOf[to] = balanceOf[to].add(value);

    if (balanceOf[from] == 0) {
      _removeHolder(self, from);
    }
    if (balanceOf[to] != 0) {
      _addHolder(self, to);
    }
  }

  function _distribute(
    Data storage self,
    mapping (address => uint256) storage balanceOf,
    uint256 supply,
    uint256 amount
  ) internal {
    for (uint256 i = 0; i < self.holders.length; i++) {
      address holder = self.holders[i];
      uint256 share = amount.mul(balanceOf[holder]).div(supply);
      if (share != 0) {
        self.withdrawableDividend[holder] = self.withdrawableDividend[holder].add(share);
      }
    }
  }

  function _sendETH(address payable dest, uint256 amount) internal {
    (bool ok, ) = dest.call{ value: amount }("");
    require(ok, "Token: ETH transfer failed");
  }
}
