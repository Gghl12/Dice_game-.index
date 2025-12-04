// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

// อินเทอร์เฟซเพื่อคุยกับเหรียญ Token
interface IERC20 {
    function transfer(address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract DiceGameToWinToken {
    IERC20 public rewardToken;      // ที่อยู่ของ Token ที่จะแจก
    address public owner;
    uint256 public betPrice = 0.001 ether; // ค่าเล่น (ไม่รวมค่า Gas)
    uint256 public rewardAmount = 100 * 10**18; // ชนะได้ 100 Tokens

    event GameResult(address player, uint8 guess, uint8 result, bool won);

    constructor(address _tokenAddress) {
        rewardToken = IERC20(_tokenAddress);
        owner = msg.sender;
    }

    // ฟังก์ชันเล่นเกม
    function play(uint8 _guess) public payable {
        require(msg.value >= betPrice, "Not enough ETH sent");
        require(_guess >= 1 && _guess <= 6, "Guess must be 1-6");
        
        // เช็คว่า Contract มี Token พอจ่ายไหม
        require(rewardToken.balanceOf(address(this)) >= rewardAmount, "Contract out of tokens");

        // *** สุ่มตัวเลข (แบบง่าย) ***
        uint8 diceResult = uint8(uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, block.prevrandao))) % 6) + 1;

        bool won = false;
        if (diceResult == _guess) {
            won = true;
            // ถ้าชนะ สั่งโอน Token ให้ผู้เล่น
            rewardToken.transfer(msg.sender, rewardAmount);
        }

        emit GameResult(msg.sender, _guess, diceResult, won);
    }

    // ฟังก์ชันถอน ETH ออกจากเกม (กำไรเจ้ามือ)
    function withdrawETH() external {
        require(msg.sender == owner);
        payable(owner).transfer(address(this).balance);
    }
    
    // ฟังก์ชันกู้คืน Token (กรณีเลิกทำเกม)
    function withdrawTokens() external {
        require(msg.sender == owner);
        rewardToken.transfer(owner, rewardToken.balanceOf(address(this)));
    }
}