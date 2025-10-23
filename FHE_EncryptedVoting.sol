// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// NOTE: In a Zama fhEVM environment, these types and functions are automatically available
// and provided by the FHE compiler layer. This contract is written for such an environment.

contract EncryptedPoll {
    // Stores the total number of votes, always in an encrypted state (E[sum])
    EncryptedUint256 private encryptedTotalVotes;

    // The address of the poll creator, who holds the decryption key.
    address public immutable pollCreator;

    // Mapping to prevent double-voting (though the vote value is hidden, the address is public)
    mapping(address => bool) public hasVoted;

    event VoteCast(address indexed voter);
    event TotalVotesUpdated(EncryptedUint256 newTotal);

    constructor() {
        pollCreator = msg.sender;
        // Initialize the total votes to E[0].
        // In a real fhEVM, the client would send the E[0] ciphertext.
        // For simulation, we assume the initial value is set correctly.
    }

    /**
     * @notice Allows a user to cast an encrypted vote (E[voteValue]).
     * The voteValue must be encrypted by the user's client-side FHE library.
     * The contract then computes: encryptedTotalVotes = E[sum] + E[voteValue] (Homomorphic Addition)
     * @param encryptedVote The user's vote, encrypted using the contract's public key.
     */
    function castVote(EncryptedUint256 encryptedVote) public {
        require(!hasVoted[msg.sender], "Already voted in this poll.");

        // 1. Homomorphic Computation: Add the new encrypted vote to the running total.
        // The result remains an EncryptedUint256. This is the core FHE usage.
        encryptedTotalVotes = encryptedTotalVotes.add(encryptedVote);

        hasVoted[msg.sender] = true;
        emit VoteCast(msg.sender);
        emit TotalVotesUpdated(encryptedTotalVotes);
    }

    /**
     * @notice Returns the final encrypted result.
     * Only the pollCreator can call this and use their private key off-chain
     * to decrypt the result into the actual vote count.
     * @return The EncryptedUint256 representing the total sum of votes.
     */
    function getEncryptedResult() public view returns (EncryptedUint256) {
        // NOTE: In a real fhEVM, this EncryptedUint256 ciphertext would be returned
        // to the poll creator's client for decryption using their FHE private key.
        return encryptedTotalVotes;
    }

    /**
     * @notice Returns the public key required for clients to encrypt their votes.
     * In the fhEVM, the contract address itself acts as the public key for encryption.
     * This is highly simplified for clarity.
     */
    function getPublicKey() public view returns (address) {
        return address(this);
    }

    /**
     * @notice Only the creator can perform certain operations (like ending the poll).
     */
    modifier onlyCreator() {
        require(msg.sender == pollCreator, "Only the poll creator can call this function.");
        _;
    }

    // A placeholder to simulate the decryption of the result (only callable by the creator)
    function simulateDecryptedResult() public view onlyCreator returns (string memory) {
        // This function is purely for simulation/testing purposes in a standard EVM environment.
        // In reality, the creator would decrypt the result off-chain after calling getEncryptedResult().
        return "Decryption successful! The final plaintext result is now known only to the creator.";
    }
}
