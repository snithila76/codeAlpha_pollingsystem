// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PollingSystem {

    struct Poll {
        string title;
        string[] options;
        uint256 endTime;
        mapping(uint256 => uint256) voteCount;
        mapping(address => bool) hasVoted;
    }

    uint256 public pollCount;
    mapping(uint256 => Poll) public polls;

    function createPoll(
        string memory _title,
        string[] memory _options,
        uint256 _duration
    ) public {
        require(_options.length >= 2, "At least 2 options required");
        require(_duration > 0, "Duration must be greater than 0");

        Poll storage newPoll = polls[pollCount];

        newPoll.title = _title;
        newPoll.endTime = block.timestamp + _duration;

        for (uint256 i = 0; i < _options.length; i++) {
            newPoll.options.push(_options[i]);
        }

        pollCount++;
    }

    function vote(uint256 _pollId, uint256 _optionIndex) public {
        Poll storage poll = polls[_pollId];

        require(block.timestamp < poll.endTime, "Poll has ended");
        require(!poll.hasVoted[msg.sender], "Already voted");
        require(_optionIndex < poll.options.length, "Invalid option");

        poll.voteCount[_optionIndex]++;
        poll.hasVoted[msg.sender] = true;
    }

    function getVoteCount(
        uint256 _pollId,
        uint256 _optionIndex
    ) public view returns (uint256) {
        return polls[_pollId].voteCount[_optionIndex];
    }

    function getWinner(
        uint256 _pollId
    ) public view returns (uint256 winningOption, uint256 highestVotes) {
        Poll storage poll = polls[_pollId];

        require(block.timestamp >= poll.endTime, "Poll is still active");

        for (uint256 i = 0; i < poll.options.length; i++) {
            if (poll.voteCount[i] > highestVotes) {
                highestVotes = poll.voteCount[i];
                winningOption = i;
            }
        }
    }
}
