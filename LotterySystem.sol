// SPDX-License-Identifier: MIT
pragma solidity ^0.8.8;

error invalidPrice();

contract Lottery {

    address[] public buyers;
    mapping(address => uint256) public addressToETH;

    uint256 public immutable ethTicketPrice;
    address winner;

    constructor() {
        ethTicketPrice = 0.001 ether;
    }
 
    function buyLottery() validBuyer public payable {
        addressToETH[msg.sender] = msg.value;
        buyers.push(msg.sender);

        if (buyers.length >= 5) { declareWinner();}
    }

    function declareWinner() internal {
        uint256 randomIndex = 
            uint256(keccak256(
        abi.encodePacked(block.timestamp, block.prevrandao, buyers.length)
        )) % buyers.length;
        winner = buyers[randomIndex];
        sendEthToWinner(winner);

        // Reset mapping for this round
        for (uint i = 0; i < buyers.length; i++) {
           addressToETH[buyers[i]] = 0;
        }

       // Clear buyers array for next round
        delete buyers;
    }

    function sendEthToWinner(address _winner) public payable {
        (bool callSuccess, ) = payable(_winner).call{value: address(this).balance}("");
        require(callSuccess, "Send failed");
    }

    modifier validBuyer() {
        if (msg.value != ethTicketPrice) revert invalidPrice();
        _;
    }

    receive() external payable { buyLottery(); }
    fallback() external payable { buyLottery();}
 
}