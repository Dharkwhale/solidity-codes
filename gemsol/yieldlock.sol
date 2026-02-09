// SPDX-License-Identifier: MIT

pragma solidity >=0.8.30;


/// @title A Simple Savings Bank with Time-Locks
/// @author Your Name
/// @notice This contract allows users to save Ether and earn a tiny bonus for patience.
contract MiniBank{
    /// @notice Stores the balance of each user in Wei
    mapping (address => uint256) public balances;
    /// @notice Stores the timestamp when funds can be unlocked
    mapping (address => uint256) public lockTime;
    /// @dev Tracks if a user has already claimed their bonus to prevent double-claiming
    mapping (address => bool) public bonusReceived;

    /// @notice Emitted when a user withdraws funds
    event sent(address indexed from, uint256 amount);

    /// @notice Emitted specifically when the bonus is added to a balance
    event bonusAwarded(address indexed to, uint256 amount);

    /// @notice Returns the caller's current bank balance
    function deposit() public payable {
        balances[msg.sender] += msg.value;
        lockTime[msg.sender] = block.timestamp + 60 seconds;
        bonusReceived[msg.sender] = false;
    }

    function getBalance () public view returns(uint256) {
        return balances[msg.sender];
    }
    /// @notice Allows a user to withdraw their funds after the lock period
    /// @dev Adds a 100 wei bonus if the user waits longer than 3 minutes
    /// @param _amount The amount of Wei to withdraw
    function withdraw(uint256 _amount) public{
        require(block.timestamp >= lockTime[msg.sender], "Money is still locked");
        if ( block.timestamp > lockTime[msg.sender] + 120 && !bonusReceived[msg.sender]) {
            balances[msg.sender] += 100;
            bonusReceived[msg.sender] = true;
            emit bonusAwarded(msg.sender, 100);
        }
        require(balances[msg.sender] >= _amount, "you dont have enough balance");
        balances[msg.sender] -= _amount;
        // transfer the amount to the user the old way
        //payable(msg.sender).transfer(_amount);

        //more recent way
        (bool success,) = msg.sender.call{value: _amount}("");
        require(success, "Failed to send Ether");
        bonusReceived[msg.sender] = true;
        emit sent(msg.sender, _amount);
    }

    function getMyLockTime() public view returns(uint256){
        return lockTime[msg.sender];
    }
    
    function getCurrentTime () public view returns(uint256) {
        return block.timestamp;
    }
    function getTimeUntilUnlock () public view returns(uint256) {
        if (block.timestamp >= lockTime[msg.sender]) {
            return 0;
        }
            return lockTime[msg.sender] - block.timestamp;
    }

    function hasReceivedBonus() public view returns(bool) {
        return bonusReceived[msg.sender];
    }

    function willGetBonus () public view returns(bool) {
        return block.timestamp > lockTime[msg.sender] + 120;
    }

    function fundBonusPool() public payable {

    }
}


