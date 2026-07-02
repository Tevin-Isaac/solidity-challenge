pragma solidity 0.7.0;

import "./IERC20.sol";
import "./IMintableToken.sol";
import "./IDividends.sol";
import "./SafeMath.sol";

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

  mapping(address => mapping(address => uint256)) private _allowances;

  address[] private _holders;
  mapping(address => uint256) private _holderIndex; // index + 1

  mapping(address => uint256) private _withdrawableDividends;

  function _updateHolder(address holder) internal {
    bool exists = _holderIndex[holder] != 0;
    bool hasBalance = balanceOf[holder] > 0;

    if (hasBalance && !exists) {
      _holders.push(holder);
      _holderIndex[holder] = _holders.length;
    }

    if (!hasBalance && exists) {
      uint256 idx = _holderIndex[holder] - 1;
      uint256 last = _holders.length - 1;

      if (idx != last) {
        address replacement = _holders[last];
        _holders[idx] = replacement;
        _holderIndex[replacement] = idx + 1;
      }

      _holders.pop();
      _holderIndex[holder] = 0;
    }
  }

  // IERC20

  function allowance(address owner, address spender)
    external
    view
    override
    returns (uint256)
  {
    return _allowances[owner][spender];
  }

  function transfer(address to, uint256 value)
    external
    override
    returns (bool)
  {
    require(balanceOf[msg.sender] >= value);

    balanceOf[msg.sender] = balanceOf[msg.sender].sub(value);
    balanceOf[to] = balanceOf[to].add(value);

    _updateHolder(msg.sender);
    _updateHolder(to);

    return true;
  }

  function approve(address spender, uint256 value)
    external
    override
    returns (bool)
  {
    _allowances[msg.sender][spender] = value;
    return true;
  }

  function transferFrom(address from, address to, uint256 value)
    external
    override
    returns (bool)
  {
    require(_allowances[from][msg.sender] >= value);
    require(balanceOf[from] >= value);

    _allowances[from][msg.sender] =
      _allowances[from][msg.sender].sub(value);

    balanceOf[from] = balanceOf[from].sub(value);
    balanceOf[to] = balanceOf[to].add(value);

    _updateHolder(from);
    _updateHolder(to);

    return true;
  }

  // IMintableToken

  function mint() external payable override {
    require(msg.value > 0);

    balanceOf[msg.sender] =
      balanceOf[msg.sender].add(msg.value);

    totalSupply = totalSupply.add(msg.value);

    _updateHolder(msg.sender);
  }

  function burn(address payable dest) external override {
    uint256 amount = balanceOf[msg.sender];
    require(amount > 0);

    balanceOf[msg.sender] = 0;
    totalSupply = totalSupply.sub(amount);

    _updateHolder(msg.sender);

    dest.transfer(amount);
  }

  // IDividends

  function getNumTokenHolders()
    external
    view
    override
    returns (uint256)
  {
    return _holders.length;
  }

  function getTokenHolder(uint256 index)
    external
    view
    override
    returns (address)
  {
    if (index == 0 || index > _holders.length) {
      return address(0);
    }

    return _holders[index - 1];
  }

  function recordDividend() external payable override {
    require(msg.value > 0);
    require(totalSupply > 0);

    for (uint256 i = 0; i < _holders.length; i++) {
      address holder = _holders[i];

      uint256 share = msg.value
        .mul(balanceOf[holder])
        .div(totalSupply);

      _withdrawableDividends[holder] =
        _withdrawableDividends[holder].add(share);
    }
  }

  function getWithdrawableDividend(address payee)
    external
    view
    override
    returns (uint256)
  {
    return _withdrawableDividends[payee];
  }

  function withdrawDividend(address payable dest)
    external
    override
  {
    uint256 amount = _withdrawableDividends[msg.sender];

    _withdrawableDividends[msg.sender] = 0;

    if (amount > 0) {
      dest.transfer(amount);
    }
  }
}