# CryptoScholar Smart Contract 🎓

A decentralized learn-to-earn platform built on the Stacks blockchain where users solve math problems and logic puzzles to earn tokens while learning.

## Overview

CryptoScholar is a Clarity smart contract that gamifies learning by rewarding users with SCHOLAR tokens for correctly solving problems. The system tracks user progress, maintains a leveling system, and allows token transfers between users.

## Features

### 🎯 Core Functionality
- **Problem Creation**: Contract owner can create educational problems with varying difficulty levels
- **Secure Verification**: Answers are verified using SHA-256 hash matching
- **Token Rewards**: Automatic token distribution upon correct answers
- **One-Time Solving**: Each user can only solve a problem once (prevents gaming the system)

### 📊 User Progression
- **SCHOLAR Token Balance**: Track your earned tokens
- **Level System**: Automatically level up every 5 problems solved
- **Statistics Tracking**: Monitor total problems solved and total earnings
- **Solution History**: Timestamp of when each problem was solved

### 💱 Token Economy
- **Token Name**: CryptoScholar Token
- **Token Symbol**: SCHOLAR
- **Transferable**: Send tokens to other users
- **Custom Rewards**: Each problem can have different reward amounts based on difficulty

## Smart Contract Structure

### Constants
```clarity
contract-owner       - Address of contract deployer
err-owner-only       - Error: Only owner can perform this action (u100)
err-not-found        - Error: Problem not found (u101)
err-already-solved   - Error: User already solved this problem (u102)
err-incorrect-answer - Error: Wrong answer submitted (u103)
err-insufficient-balance - Error: Not enough tokens to transfer (u104)
```

### Data Maps

**problems**: Stores all problem data
- `question`: The problem text (up to 256 characters)
- `answer-hash`: SHA-256 hash of the correct answer
- `reward`: Token amount awarded for solving
- `difficulty`: Problem difficulty level (1-5)
- `active`: Whether the problem is currently available
- `solver-count`: Total number of users who solved it

**user-balances**: Tracks SCHOLAR token balance for each user

**user-solved-problems**: Records which problems each user has solved

**user-stats**: Aggregated statistics per user
- `total-solved`: Total number of problems solved
- `total-earned`: Total SCHOLAR tokens earned
- `level`: Current user level

## Functions

### Read-Only Functions

#### `get-balance`
Get a user's SCHOLAR token balance.
```clarity
(get-balance principal)
```

#### `get-problem`
Retrieve problem details by ID.
```clarity
(get-problem uint)
```

#### `get-user-stats`
Get aggregated statistics for a user.
```clarity
(get-user-stats principal)
```

#### `has-solved`
Check if a user has solved a specific problem.
```clarity
(has-solved principal uint)
```

#### `get-total-problems`
Get the total number of problems created.
```clarity
(get-total-problems)
```

#### `get-token-info`
Get token name and symbol.
```clarity
(get-token-info)
```

### Public Functions

#### `create-problem` (Owner Only)
Create a new problem with encrypted answer.
```clarity
(create-problem 
  (question (string-utf8 256))
  (answer-hash (buff 32))
  (reward uint)
  (difficulty uint)
)
```

**Parameters:**
- `question`: The problem text
- `answer-hash`: SHA-256 hash of the correct answer
- `reward`: Number of SCHOLAR tokens to award
- `difficulty`: Difficulty level (1=easy, 5=expert)

**Returns:** Problem ID

#### `solve-problem`
Submit an answer to a problem.
```clarity
(solve-problem (problem-id uint) (answer (string-utf8 128)))
```

**Parameters:**
- `problem-id`: ID of the problem to solve
- `answer`: Your answer as a string

**Returns:** Reward amount, new balance, and new level

#### `deactivate-problem` (Owner Only)
Deactivate a problem (makes it unsolvable).
```clarity
(deactivate-problem uint)
```

#### `transfer`
Transfer SCHOLAR tokens to another user.
```clarity
(transfer (amount uint) (recipient principal))
```

## Usage Examples

### For Contract Owner

**1. Create a Problem**
```clarity
;; First, generate the SHA-256 hash of your answer (e.g., "42")
;; Hash: 0x73475cb40a568e8da8a045ced110137e159f890ac4da883b6b17dc651b3a8049

(contract-call? .cryptoscholar create-problem
  u"What is 6 × 7?"
  0x73475cb40a568e8da8a045ced110137e159f890ac4da883b6b17dc651b3a8049
  u15
  u2
)
```

**2. Deactivate a Problem**
```clarity
(contract-call? .cryptoscholar deactivate-problem u1)
```

### For Users

**1. View a Problem**
```clarity
(contract-call? .cryptoscholar get-problem u1)
```

**2. Solve a Problem**
```clarity
(contract-call? .cryptoscholar solve-problem u1 u"42")
```

**3. Check Your Balance**
```clarity
(contract-call? .cryptoscholar get-balance tx-sender)
```

**4. View Your Stats**
```clarity
(contract-call? .cryptoscholar get-user-stats tx-sender)
```

**5. Transfer Tokens**
```clarity
(contract-call? .cryptoscholar transfer u50 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Generating Answer Hashes

To create a problem, you need to hash the answer using SHA-256. Here's how:

### Using Clarity Console
```clarity
(sha256 (unwrap-panic (to-consensus-buff? u"42")))
```

### Using Command Line (Unix/Linux/Mac)
```bash
echo -n "42" | openssl dgst -sha256 -binary | xxd -p
```

### Using Python
```python
import hashlib
answer = "42"
hash_object = hashlib.sha256(answer.encode())
print("0x" + hash_object.hexdigest())
```

### Using JavaScript
```javascript
const crypto = require('crypto');
const answer = "42";
const hash = crypto.createHash('sha256').update(answer).digest('hex');
console.log("0x" + hash);
```

## Level System

Users automatically level up as they solve more problems:
- **Level 1**: 0-4 problems solved
- **Level 2**: 5-9 problems solved
- **Level 3**: 10-14 problems solved
- And so on... (1 level per 5 problems)

## Security Features

- **One Solution Per User**: Prevents users from earning rewards multiple times for the same problem
- **Owner-Only Problem Management**: Only the contract owner can create or deactivate problems
- **Hash-Based Verification**: Answers are never stored in plain text
- **Balance Checks**: Transfers require sufficient token balance
- **Active Status**: Deactivated problems cannot be solved

## Deployment

1. Deploy the contract to Stacks blockchain (testnet or mainnet)
2. The deployer becomes the contract owner
3. One sample problem is automatically created upon deployment
4. Start creating problems and let users earn!

## Example Problem Types

**Math Problems:**
- "What is 15 + 27?" → Answer: "42"
- "Calculate 12 × 8" → Answer: "96"

**Logic Puzzles:**
- "What comes next: 2, 4, 8, 16, __?" → Answer: "32"
- "If A=1, B=2, C=3, what is CAB?" → Answer: "312"

**Word Problems:**
- "A train travels 60mph for 3 hours. Distance?" → Answer: "180"

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Problem doesn't exist or is inactive |
| u102 | err-already-solved | User already solved this problem |
| u103 | err-incorrect-answer | Submitted answer is wrong |
| u104 | err-insufficient-balance | Not enough tokens for transfer |

## Testing

Recommended test scenarios:
1. Create problems with varying difficulties and rewards
2. Solve problems with correct and incorrect answers
3. Attempt to solve the same problem twice
4. Test token transfers between users
5. Verify level progression
6. Test owner-only functions with non-owner accounts

## Roadmap Ideas

Future enhancements could include:
- Time-limited challenges with bonus rewards
- Leaderboards for top solvers
- Problem categories (Math, Logic, Science)
- Collaborative problem solving
- NFT badges for achievements
- Difficulty-based reward multipliers
- Problem voting/rating system

## License

This smart contract is open source and available for educational purposes.

## Contributing

To contribute:
1. Fork the repository
2. Create your feature branch
3. Test thoroughly on Stacks testnet
4. Submit a pull request

## Support

For issues, questions, or suggestions, please open an issue in the repository.

---

**Built with ❤️ on Stacks Blockchain using Clarity**