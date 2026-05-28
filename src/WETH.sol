// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

//The deposit flow is that we transfer ETH into the contract, and we call _mint which mint a syntetic 1 to 1 WETH ERC20 while our ETH is on the contract. Function _mint() calls _update which updates the totalSupply and balances mapping as well.
//The withdrawal flow is that we check that balances[msg.sender] is >= to amount. Then we call the _burn function from the ERC20 contract, which updates the mappings balances and totalSupply. Then the contract executes a low level call to transfer the native ETH to msg.sender.

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract WETH is ERC20("Wrapped Ether", "WETH") {
    error InsufficientBalance();
    error ETHTransferFailed();

    function deposit() external payable {
        _mint(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external {
        if (balanceOf(msg.sender) < amount) revert InsufficientBalance();

        _burn(msg.sender, amount);

        (bool success,) = msg.sender.call{value: amount}("");
        if (!success) revert ETHTransferFailed(); // Important check because if we do not revert, the balance get debited even though the user did not get the ETH.
    }
}
