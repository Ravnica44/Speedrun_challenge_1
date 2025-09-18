// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./ExampleExternalContract.sol";

contract Staker {
    ExampleExternalContract public exampleExternalContract;

    mapping(address => uint256) public balances;
    uint256 public constant threshold = 1 ether;
    uint256 public deadline = block.timestamp + 72 hours;
    bool openForWithdraw = false;

    event Stake(address indexed sender, uint256 amount);

    constructor(address exampleExternalContractAddress) {
        exampleExternalContract = ExampleExternalContract(exampleExternalContractAddress);
    }

    // Collect funds in a payable `stake()` function and track individual `balances` with a mapping:
    function stake() public payable {
        balances[msg.sender] += msg.value;
        console.log("Sender balance: ", balances[msg.sender]);
        emit Stake(msg.sender, msg.value);
    }
    // (Make sure to add a `Stake(address,uint256)` event and emit it for the frontend `All Stakings` tab to display)

    // After some `deadline` allow anyone to call an `execute()` function
    function execute() public {
        // If the deadline has passed and the threshold is met, it should call `exampleExternalContract.complete{value: address(this).balance}()`
        if (block.timestamp >= deadline) {
            if (address(this).balance >= threshold) {
                exampleExternalContract.complete{value: address(this).balance}();
                console.log("Contract balance sent to ExampleExternalContract");
            }
             // If the `threshold` was not met, allow everyone to call a `withdraw()` function to withdraw their balance
            else{
                openForWithdraw = true;
                console.log("Threshold not met, you can withdraw your balance");
                //withdraw();
            }
        }
    }

    function withdraw() public {
        require(openForWithdraw, "You cannot withdraw at the moment");
        // send all Ether to owner
        (bool success,) = msg.sender.call{value: balances[msg.sender]}("");
        require(success, "Failed to send Ether");
    }
   
    // Add a `timeLeft()` view function that returns the time left before the deadline for the frontend
    function timeLeft() public view returns (uint256) {
        if (block.timestamp >= deadline)
            return 0;
        else return (deadline - block.timestamp);
    }

    // Add the `receive()` special function that receives eth and calls stake()
    receive() external payable {
        stake();
    }
}
