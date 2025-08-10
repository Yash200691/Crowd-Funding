// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

contract CrowdFund {

    struct Campaign {
        address payable owner;
        string title;
        string description;
        uint256 targetAmount;
        uint256 deadline;
        uint256 amountCollected;
        mapping(address => uint256) contributors;
        uint256 contributorsCount;
        bool isActive;
    }

    mapping(uint256 => Campaign) public campaigns;
    uint256 public campaignCount;

    function numberOfCampaigns() public view returns (uint256) {
    return campaignCount;
}


    event CampaignCreated(
        uint256 indexed id,
        address indexed owner,
        string title,
        uint256 targetAmount,
        uint256 deadline
    );
    event ContributionMade(
        uint256 indexed campaignId,
        address indexed contributor,
        uint256 amount
    );
    event FundsWithdrawn(
        uint256 indexed campaignId,
        address indexed recipient,
        uint256 amount
    );
    event RefundIssued(
        uint256 indexed campaignId,
        address indexed contributor,
        uint256 amount
    );

    

    function createCampaign(
        address _owner,
        string memory _title,
        string memory _description,
        uint256 _targetAmount,
        uint256 _deadline
    ) public returns (uint256) {
        require(_targetAmount > 0, "Target amount must be greater than 0");
        require(_deadline > block.timestamp, "Deadline must be in the future");
        require(_owner != address(0), "Owner address cannot be zero");

        Campaign storage newCampaign = campaigns[campaignCount];
        newCampaign.owner = payable(_owner);
        newCampaign.title = _title;
        newCampaign.description = _description;
        newCampaign.targetAmount = _targetAmount;
        newCampaign.deadline = _deadline;
        newCampaign.amountCollected = 0;
        newCampaign.contributorsCount = 0;
        newCampaign.isActive = true;

        campaignCount++;

        emit CampaignCreated(
            campaignCount,
            _owner,
            _title,
            _targetAmount,
            _deadline
        );

        return campaignCount;
    }

    function contribute(uint256 _id) public payable {
        require(_id > 0 && _id <= campaignCount, "Campaign does not exist");
        Campaign storage currentCampaign = campaigns[_id];
        require(currentCampaign.isActive, "Campaign is not active");
        require(block.timestamp < currentCampaign.deadline, "Campaign has ended");
        require(msg.value > 0, "Contribution must be greater than 0 Ether");

        if (currentCampaign.contributors[msg.sender] == 0) {
            currentCampaign.contributorsCount++;
        }
        currentCampaign.contributors[msg.sender] += msg.value;
        currentCampaign.amountCollected += msg.value;

        if (currentCampaign.amountCollected >= currentCampaign.targetAmount) {
            currentCampaign.isActive = false;
        }

        emit ContributionMade(_id, msg.sender, msg.value);
    }

    function withdrawFunds(uint256 _id) public {
        require(_id > 0 && _id <= campaignCount, "Campaign does not exist");
        Campaign storage currentCampaign = campaigns[_id];
        require(msg.sender == currentCampaign.owner, "Only campaign owner can withdraw");
        require(currentCampaign.amountCollected >= currentCampaign.targetAmount, "Target amount not met");
        require(currentCampaign.isActive == false, "Campaign is still active or already refunded");

        (bool success, ) = currentCampaign.owner.call{value: currentCampaign.amountCollected}("");
        require(success, "Failed to send Ether to owner");

        uint256 amountToWithdraw = currentCampaign.amountCollected;
        currentCampaign.amountCollected = 0;

        emit FundsWithdrawn(_id, currentCampaign.owner, amountToWithdraw);
    }

    function refund(uint256 _id) public {
        require(_id > 0 && _id <= campaignCount, "Campaign does not exist");
        Campaign storage currentCampaign = campaigns[_id];
        require(block.timestamp >= currentCampaign.deadline, "Campaign has not ended yet");
        require(currentCampaign.amountCollected < currentCampaign.targetAmount, "Campaign met its target");

        uint256 contributedAmount = currentCampaign.contributors[msg.sender];
        require(contributedAmount > 0, "You did not contribute to this campaign");

        currentCampaign.contributors[msg.sender] = 0;

        (bool success, ) = msg.sender.call{value: contributedAmount}("");
        require(success, "Failed to send Ether back to contributor");

        emit RefundIssued(_id, msg.sender, contributedAmount);
    }

    function getCampaign(uint256 _id) public view returns (
        address owner,
        string memory title,
        string memory description,
        uint256 targetAmount,
        uint256 deadline,
        uint256 amountCollected,
        uint256 contributorsCount,
        bool isActive
    ) {
        require(_id > 0 && _id <= campaignCount, "Campaign does not exist");
        Campaign storage campaign = campaigns[_id];
        return (
            campaign.owner,
            campaign.title,
            campaign.description,
            campaign.targetAmount,
            campaign.deadline,
            campaign.amountCollected,
            campaign.contributorsCount,
            campaign.isActive
        );
    }

    function getCampaigns() public view returns (uint256[] memory) {
        uint256[] memory allCampaignIds = new uint256[](campaignCount);
        for (uint256 i = 0; i < campaignCount; i++) {
            allCampaignIds[i] = i + 1;
        }
        return allCampaignIds;
    }

    function getContributorAmount(uint256 _id, address _contributor) public view returns (uint256) {
        require(_id > 0 && _id <= campaignCount, "Campaign does not exist");
        return campaigns[_id].contributors[_contributor];
    }
}