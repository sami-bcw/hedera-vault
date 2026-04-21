pragma solidity ^0.8.24;

contract MainContract {
    address public immutable owner;
    bool public paused;

    uint256 public dailyLimit;
    uint256 public amountWithdrawnToday;
    uint256 public lastWithdrawalDay; // Stores the day (unix timestamp / 1 day)

    // Reentrancy guard
    bool private _notEntered;

    // Events
    event Deposit(address indexed sender, uint256 amount);
    event Withdrawal(address indexed recipient, uint256 amount);
    event Paused(address indexed actor);
    event Unpaused(address indexed actor);
    event DailyLimitUpdated(uint256 newLimit);

    constructor(uint256 _initialDailyLimit) {
        require(_initialDailyLimit >= 0, "MC: Initial daily limit cannot be negative"); // Although uint256, good practice
        owner = msg.sender;
        paused = false;
        dailyLimit = _initialDailyLimit;
        // Initialize lastWithdrawalDay to ensure first withdrawal logic works correctly.
        // It will be updated upon the first withdrawal or when a new day starts.
        lastWithdrawalDay = block.timestamp / 1 days;
        _notEntered = true;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "MC: Not owner");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "MC: Contract is paused");
        _;
    }

    modifier nonReentrant() {
        require(_notEntered, "MC: Reentrant call");
        _notEntered = false;
        _;
 // Execute the function logic
        _notEntered = true; // Ensure it's reset after function execution
    }

    // Allows sending HBAR directly to the contract
    receive() external payable {
        require(msg.value > 0, "MC: Deposit amount must be greater than zero");
        emit Deposit(msg.sender, msg.value);
    }

    // Allows sending HBAR with an unrecognized function call
    fallback() external payable {
        require(msg.value > 0, "MC: Deposit amount must be greater than zero");
        emit Deposit(msg.sender, msg.value);
    }

    // Explicit function for depositing HBAR
    function deposit() public payable {
        require(msg.value > 0, "MC: Deposit amount must be greater than zero");
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(address _to, uint256 _amount)
        external
        onlyOwner
        whenNotPaused
        nonReentrant
    {
        require(_to != address(0), "MC: Invalid recipient address");
        require(_amount > 0, "MC: Withdrawal amount must be greater than zero");
        require(address(this).balance >= _amount, "MC: Insufficient balance");

        // Daily limit check
        uint256 currentDay = block.timestamp / 1 days;
        if (currentDay > lastWithdrawalDay) {
            amountWithdrawnToday = 0; // Reset for a new day
            lastWithdrawalDay = currentDay;
        }

        require(amountWithdrawnToday + _amount <= dailyLimit, "MC: Daily withdrawal limit exceeded");

        amountWithdrawnToday += _amount;

        (bool success, ) = _to.call{value: _amount}("");
        require(success, "MC: Transfer failed");

        emit Withdrawal(_to, _amount);
    }

    function pause() external onlyOwner {
        require(!paused, "MC: Already paused");
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyOwner {
        require(paused, "MC: Not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }

    function setDailyLimit(uint256 _newLimit) external onlyOwner {
        require(_newLimit >= 0, "MC: Daily limit cannot be negative"); // Although uint256
        dailyLimit = _newLimit;
        emit DailyLimitUpdated(_newLimit);
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
