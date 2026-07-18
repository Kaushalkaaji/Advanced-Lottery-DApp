// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract AdvancedLottery {

    address public manager;
    uint public currentRound;
    uint public ticketPrice;

    struct Ticket {
        uint ticketId;
        address player;
    }

    struct Winner {
        uint round;
        address winner;
        uint prize;
        uint ticketId;
    }

    Ticket[] private tickets;
    Winner[] public winnerHistory;

    uint private nextTicketId = 1;

    event LotteryEntered(
        uint indexed round,
        uint indexed ticketId,
        address indexed player
    );

    event WinnerSelected(
        uint indexed round,
        address indexed winner,
        uint prize,
        uint ticketId
    );

    event NewRoundStarted(
        uint indexed round
    );

    modifier onlyManager() {
        require(msg.sender == manager, "Only manager");
        _;
    }

    constructor(uint _ticketPrice) {
        manager = msg.sender;
        ticketPrice = _ticketPrice;
        currentRound = 1;
    }

    function enterLottery() public payable {

        require(msg.value == ticketPrice, "Incorrect ticket price");

        tickets.push(
            Ticket({
                ticketId: nextTicketId,
                player: msg.sender
            })
        );

        emit LotteryEntered(
            currentRound,
            nextTicketId,
            msg.sender
        );

        nextTicketId++;
    }

    function getPlayers()
        public
        view
        returns(address[] memory)
    {
        address[] memory players = new address[](tickets.length);

        for(uint i = 0; i < tickets.length; i++){
            players[i] = tickets[i].player;
        }

        return players;
    }

    function getTickets()
        public
        view
        returns(Ticket[] memory)
    {
        return tickets;
    }

    function random() private view returns(uint){

        return uint(
            keccak256(
                abi.encodePacked(
                    block.timestamp,
                    block.prevrandao,
                    block.number,
                    tickets.length
                )
            )
        );
    }

    function pickWinner()
        public
        onlyManager
    {

        require(
            tickets.length >= 3,
            "Minimum 3 tickets required"
        );

        uint winnerIndex = random() % tickets.length;

        Ticket memory winningTicket = tickets[winnerIndex];

        uint prize = address(this).balance;

        payable(winningTicket.player).transfer(prize);

        winnerHistory.push(
            Winner({
                round: currentRound,
                winner: winningTicket.player,
                prize: prize,
                ticketId: winningTicket.ticketId
            })
        );

        emit WinnerSelected(
            currentRound,
            winningTicket.player,
            prize,
            winningTicket.ticketId
        );

        delete tickets;

        currentRound++;

        emit NewRoundStarted(currentRound);
    }

    function updateTicketPrice(uint newPrice)
        public
        onlyManager
    {
        ticketPrice = newPrice;
    }

    function getBalance()
        public
        view
        onlyManager
        returns(uint)
    {
        return address(this).balance;
    }

    function totalTickets()
        public
        view
        returns(uint)
    {
        return tickets.length;
    }

    function totalRounds()
        public
        view
        returns(uint)
    {
        return currentRound;
    }

    function totalWinners()
        public
        view
        returns(uint)
    {
        return winnerHistory.length;
    }
}