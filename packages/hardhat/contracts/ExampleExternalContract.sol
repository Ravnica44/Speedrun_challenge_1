// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

contract ExampleExternalContract {
    bool public completed;

    modifier notCompleted() {
        require(!completed, "Already completed!");
        _;
    }

    function complete() public payable {
        completed = true;
    }
}
