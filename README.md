# Hedera-Compatible HBAR Vault

This project provides a minimal Solidity smart contract for a secure HBAR vault, designed to be compatible with the Hedera EVM. It functions as a basic multi-feature wallet for managing HBAR funds.

## File Structure

-   `contracts/MainContract.sol`: Contains the Solidity smart contract defining the HBAR vault logic.
-   `README.md`: This file, explaining the project.

## Contract Features

1.  **Owner-Controlled**: The contract has an `owner` address set during deployment (immutable), which has exclusive rights to administrative functions like withdrawals, pausing, and updating the daily limit.

2.  **Deposits**:
    *   **Receive Function (`receive()`):** HBAR sent directly to the contract without any specific function call will be accepted.
    *   **Fallback Function (`fallback()`):** If HBAR is sent with an unrecognized function call, it will also be accepted.
    *   **Explicit `deposit()` Function:** An optional `deposit()` function is available for explicit HBAR deposits, providing clarity for intent.
    *   All deposits require a non-zero amount and emit a `Deposit` event.

3.  **Withdrawals**:
    *   The `withdraw(address to, uint256 amount)` function allows the `owner` to send a specified `amount` of HBAR to a `to` address.
    *   Transfers use the `call` low-level function for security and flexibility, with success checks.
    *   Requires the `to` address to be valid (non-zero) and the contract to have sufficient balance.
    *   Withdrawals are subject to daily limits and the contract's paused status.
    *   A `Withdrawal` event is emitted upon successful transfer.

4.  **Daily Withdrawal Limit**:
    *   A `dailyLimit` can be set by the owner during deployment or updated later via `setDailyLimit()`.
    *   The contract tracks `amountWithdrawnToday` and resets it at the start of each new day (based on `block.timestamp / 1 days`).
    *   Withdrawals that would cause the `amountWithdrawnToday` to exceed the `dailyLimit` are blocked.
    *   The owner can update the `dailyLimit` via the `setDailyLimit()` function, which emits a `DailyLimitUpdated` event.

5.  **Pause/Unpause Mechanism**:
    *   The `owner` can `pause()` or `unpause()` the contract.
    *   When paused, the `withdraw` function is disabled, preventing any HBAR outflows, ensuring emergency control.
    *   `Paused` and `Unpaused` events are emitted when the contract's state changes.

6.  **Reentrancy Guard**:
    *   A `nonReentrant` modifier protects the `withdraw` function, preventing reentrancy attacks by ensuring that a function cannot be re-executed while an earlier execution of the same function (or any other function protected by the same guard) is still in progress.

7.  **Balance Inquiry**:
    *   The `getBalance()` view function allows anyone to check the current HBAR balance held by the contract.

This contract provides a robust foundation for an HBAR vault, prioritizing security and common wallet functionalities.
