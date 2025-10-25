# StoryWeave 

A decentralized narrative publishing platform where authors submit manuscripts and readers fund them through blockchain-based subscriptions with chapter-by-chapter milestone releases.

## Overview

StoryWeave revolutionizes publishing by connecting authors directly with readers. Manuscripts are divided into chapters, with advance payments released as each chapter is completed and approved by the publishing editor.

## Key Features

- **Manuscript Proposals**: Authors submit story concepts with detailed synopses
- **Reader-Backed Publishing**: Community members subscribe to fund stories
- **Chapter-Based Milestones**: Advance payments released per completed chapter
- **Reader Consensus**: 55% endorsement required for manuscript publication
- **Transparent Process**: All chapters and editorial notes recorded on-chain

## Core Concepts

### Literary Manuscripts
Each manuscript proposal includes:
- Story title and narrative synopsis
- Total advance payment
- Multiple chapters (1-5 per manuscript)
- Reading period (~7 days)

### Story Chapters
Individual sections of the narrative:
- Chapter-specific advance allocations
- Outline descriptions
- Editorial notes
- Status tracking (Drafting → Revising → Published)

### Reader Subscriptions
Community funding mechanism:
- Minimum 200 STX subscription
- Endorse or reject manuscript
- Voting voice based on subscription amount

## Smart Contract Functions

### For Authors

**propose-literary-manuscript**
```clarity
(propose-literary-manuscript 
    "The Blockchain Chronicles" 
    "A dystopian thriller set in a world where all data lives on-chain..." 
    u5000000 
    u5)
```

**design-story-chapter**
```clarity
(design-story-chapter manuscript-id u0 u1000000 "Chapter 1: Genesis Block - Our hero discovers...")
```

**submit-editorial-notes**
```clarity
(submit-editorial-notes manuscript-id chapter-id "Completed first draft with major plot developments...")
```

### For Readers

**provide-reader-subscription**
```clarity
(provide-reader-subscription manuscript-id true u500)
```

### For Publishing Editor (Admin)

**approve-chapter-completion**
```clarity
(approve-chapter-completion manuscript-id chapter-id)
```

## Read-Only Functions

- `get-literary-manuscript` - Retrieve manuscript details
- `get-story-chapter` - View chapter information
- `get-reader-subscription` - Check subscription status
- `get-manuscript-verdict` - Determine publication decision
- `get-manuscript-counter` - Total manuscripts proposed
- `get-reader-library` - View reader's investment history

## Manuscript Status Flow

```
READING → (consensus reached) → PUBLISHED/REJECTED
   ↓
DRAFTING → REVISING → PUBLISHED
   ↓
BESTSELLER (all chapters published)
```

## Constants & Limits

- **Minimum Subscription**: 200 STX
- **Reading Period**: 672 blocks (~7 days)
- **Publication Threshold**: 55%
- **Max Advance**: 600,000,000 microSTX
- **Chapter Limit**: 1-5 per manuscript
- **Min Title**: 8 characters
- **Min Synopsis**: 20 characters

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u400 | ERR_EDITOR_ONLY | Action restricted to publishing editor |
| u401 | ERR_INVALID_MANUSCRIPT | Manuscript ID doesn't exist |
| u402 | ERR_DUPLICATE_SUBSCRIPTION | Already subscribed to this manuscript |
| u403 | ERR_INSUFFICIENT_SUBSCRIPTION | Below minimum subscription amount |
| u404 | ERR_READING_CLOSED | Reading period ended |
| u405 | ERR_CHAPTER_INVALID | Invalid chapter configuration |
| u406 | ERR_MANUSCRIPT_NOT_PUBLISHED | Manuscript needs publication approval |
| u407 | ERR_INVALID_ADVANCE | Advance outside valid range |
| u408 | ERR_INVALID_CHAPTER_COUNT | Invalid number of chapters |
| u409 | ERR_INVALID_TITLE | Story title too short |
| u410 | ERR_INVALID_SYNOPSIS | Synopsis too short |

## Use Cases

1. **Serial Fiction**: Fund chapter-by-chapter releases
2. **Indie Publishing**: Support independent authors
3. **Fan-Funded Sequels**: Readers vote for continuation
4. **Interactive Narratives**: Community-driven storytelling
5. **Genre Experiments**: Back unconventional narratives

## Security Features

- Single subscription per reader per manuscript
- Time-locked reading periods
- Chapter-based advance releases
- Immutable editorial records
- Weighted voting system

## Publishing Workflow

### Reading Phase
- Author submits manuscript with synopsis
- Readers review and subscribe
- 7-day window for community decision

### Chapter Writing
- Author outlines each chapter
- Submits editorial notes upon completion
- Publishing editor reviews and approves

### Advance Distribution
- Funds locked in smart contract
- Released per published chapter
- Automatic STX transfer on approval

## Future Enhancements

- NFT book ownership
- Royalty distribution system
- Reader achievement badges
- Author reputation scoring
- Multi-language support
- Audio book integration

## Example Manuscript Structure

```
Manuscript: "Chronicles of the Cryptoverse"
Advance Payment: 5,000,000 microSTX
Chapters: 5

Chapter 0: "The Genesis" (1,000,000 STX)
Chapter 1: "Mining Minds" (1,000,000 STX)
Chapter 2: "Smart Contracts" (1,000,000 STX)
Chapter 3: "The Fork" (1,000,000 STX)
Chapter 4: "Decentralized Dreams" (1,000,000 STX)
```

## Reader Benefits

- **Early Access**: First to read new chapters
- **Discovery Power**: Vote on what gets published
- **Direct Support**: Fund authors without middlemen
- **Community Voice**: Influence story direction
- **Collectible Content**: Own participation in literary history

## Author Benefits

- **Direct Funding**: No traditional publisher gatekeeping
- **Creative Freedom**: Maintain full artistic control
- **Fan Engagement**: Build direct reader relationships
- **Transparent Payments**: Clear chapter-based compensation
- **Global Audience**: Reach readers worldwide

## Community Features

- **Reader Reviews**: On-chain feedback system
- **Author Q&A**: Direct engagement opportunities
- **Reading Groups**: Community discussion
- **Chapter Previews**: Sample before subscribing
- **Subscription Tiers**: Multiple support levels

## Tokenomics

### For Authors
- Receive advance per chapter
- Keep 100% of subscription funds
- No platform fees on advances
- Transparent payment schedule

### For Readers
- Vote with subscription size
- Early access to chapters
- Influence publication decisions
- Potential profit sharing

## Success Metrics

Track manuscript performance:
- Subscription velocity
- Endorsement ratio
- Chapter completion rate
- Reader engagement
- Community sentiment
