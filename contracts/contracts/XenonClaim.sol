// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// XenonClaim — USDC airdrop claim
contract XenonClaim {
    address public owner;
    mapping(address => uint256) public allocated;
    mapping(address => bool)    public claimed;
    uint256 public totalAllocated;
    uint256 public totalClaimed;
    bool    public claimOpen;
    event Allocated(address indexed user, uint256 amount);
    event Claimed(address indexed user, uint256 amount);
    event Funded(uint256 amount);
    constructor() { owner = msg.sender; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function setAllocations(address[] calldata users, uint256[] calldata amounts) external onlyOwner {
        require(users.length == amounts.length, "Length mismatch");
        for (uint256 i = 0; i < users.length; i++) {
            totalAllocated  -= allocated[users[i]];
            allocated[users[i]] = amounts[i];
            totalAllocated  += amounts[i];
            emit Allocated(users[i], amounts[i]);
        }
    }
    function openClaim(bool open) external onlyOwner { claimOpen = open; }
    function claim() external {
        require(claimOpen, "Claim not open");
        require(!claimed[msg.sender], "Already claimed");
        require(allocated[msg.sender] > 0, "No allocation");
        require(address(this).balance >= allocated[msg.sender], "Insufficient funds");
        claimed[msg.sender] = true;
        totalClaimed += allocated[msg.sender];
        payable(msg.sender).transfer(allocated[msg.sender]);
        emit Claimed(msg.sender, allocated[msg.sender]);
    }
    function fund() external payable { emit Funded(msg.value); }
    receive() external payable {}
}