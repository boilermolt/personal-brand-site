# Token Swap Module (Optional)

Add a token purchase widget to your site for users to buy your creator coin (e.g., Zora tokens).

## Prerequisites

- Your token contract address
- DEX integration (Uniswap, Zora, etc.)
- Connected wallet (RainbowKit already set up)

## Setup

### 1. Install Dependencies

```bash
npm install @uniswap/sdk-core @uniswap/v3-sdk
```

### 2. Configure Token Details

Add to `.env.local`:

```bash
NEXT_PUBLIC_TOKEN_CONTRACT_ADDRESS=0x...
NEXT_PUBLIC_TOKEN_SYMBOL=YOUR
NEXT_PUBLIC_TOKEN_NAME=Your Token
NEXT_PUBLIC_SWAP_ROUTER_ADDRESS=0x... # Uniswap V3 router
```

### 3. Create Swap Component

Create `components/token-swap.tsx`:

```typescript
'use client';

import { useState } from 'react';
import { useAccount, useWriteContract } from 'wagmi';
import { parseEther } from 'viem';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';

export function TokenSwap() {
  const { address, isConnected } = useAccount();
  const [amount, setAmount] = useState('');
  const { writeContract } = useWriteContract();

  const handleSwap = async () => {
    if (!isConnected || !amount) return;

    // Implement swap logic here
    // Use Uniswap SDK or direct contract calls
  };

  return (
    <div className="border rounded-lg p-6">
      <h3 className="text-lg font-semibold mb-4">Buy {process.env.NEXT_PUBLIC_TOKEN_SYMBOL}</h3>
      
      {!isConnected ? (
        <p className="text-sm text-muted-foreground">Connect your wallet to purchase</p>
      ) : (
        <div className="space-y-4">
          <div>
            <label className="text-sm font-medium">Amount (ETH)</label>
            <Input
              type="number"
              value={amount}
              onChange={(e) => setAmount(e.target.value)}
              placeholder="0.1"
            />
          </div>
          <Button onClick={handleSwap} className="w-full">
            Swap ETH for {process.env.NEXT_PUBLIC_TOKEN_SYMBOL}
          </Button>
        </div>
      )}
    </div>
  );
}
```

### 4. Add to Page

Import and use the component on your desired page:

```typescript
import { TokenSwap } from '@/components/token-swap';

export default function Page() {
  return (
    <div>
      {/* Your content */}
      <TokenSwap />
    </div>
  );
}
```

## Zora-Specific Integration

For Zora creator coins, use the Zora SDK:

```bash
npm install @zoralabs/zora-721-contracts
```

Example integration:

```typescript
import { ZoraCreator1155Impl__factory } from '@zoralabs/zora-721-contracts';

const contract = ZoraCreator1155Impl__factory.connect(
  process.env.NEXT_PUBLIC_TOKEN_CONTRACT_ADDRESS!,
  signer
);

await contract.mintWithRewards(
  to, // recipient
  tokenId,
  quantity,
  minterArguments,
  { value: parseEther(amount) }
);
```

## Uniswap V3 Swap Example

For ERC-20 tokens on Uniswap:

```typescript
import { Trade } from '@uniswap/v3-sdk';
import { TradeType } from '@uniswap/sdk-core';

// Build trade route
const trade = await Trade.fromRoute(
  route,
  amountIn,
  TradeType.EXACT_INPUT
);

// Execute swap via router contract
const params = SwapRouter.swapCallParameters([trade], {
  slippageTolerance: new Percent(50, 10_000), // 0.5%
  deadline: Math.floor(Date.now() / 1000) + 60 * 20, // 20 minutes
  recipient: address,
});
```

## Display Token Balance

Show user's current token balance:

```typescript
import { useReadContract } from 'wagmi';
import { erc20Abi } from 'viem';

const { data: balance } = useReadContract({
  address: process.env.NEXT_PUBLIC_TOKEN_CONTRACT_ADDRESS as `0x${string}`,
  abi: erc20Abi,
  functionName: 'balanceOf',
  args: [address!],
});
```

## Security Considerations

- **Slippage protection**: Always set max slippage tolerance
- **Deadline**: Include transaction deadline
- **Amount validation**: Validate input amounts client-side
- **Error handling**: Handle failed transactions gracefully
- **Gas estimation**: Show estimated gas costs before swap

## Testing

1. Test on testnet first (Sepolia, Mumbai)
2. Use small amounts initially
3. Verify token balance updates after swap
4. Test with multiple wallets
5. Check transaction history in block explorer

## UI/UX Best Practices

- Show estimated output amount before swap
- Display gas fees
- Add loading states during transaction
- Show success/error messages
- Link to transaction on block explorer
- Add "what you'll receive" preview
- Include token info (price, market cap) if available

## Recommended Placement

Consider adding the swap widget to:
- Homepage (featured section)
- Dedicated "/buy" page
- About page (support the creator)
- Portfolio page (for project-specific tokens)
