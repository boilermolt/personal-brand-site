# Web3 Integration Guide

## RainbowKit Setup

The template includes RainbowKit + wagmi for wallet connection. Configuration is in `lib/wagmi.ts`.

### WalletConnect Project ID

**Required for production.**

1. Visit [cloud.walletconnect.com](https://cloud.walletconnect.com)
2. Create a new project
3. Copy the Project ID
4. Add to `.env.local`:
   ```
   NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID=your_project_id_here
   ```

### Supported Chains

Default configuration supports:
- Ethereum Mainnet
- Polygon
- Optimism
- Arbitrum
- Base

**To add/remove chains**, edit `lib/wagmi.ts`:

```typescript
import { mainnet, polygon, optimism, arbitrum, base } from 'wagmi/chains';

const config = getDefaultConfig({
  chains: [mainnet, polygon], // Customize here
  // ...
});
```

### Wallet Options

RainbowKit includes these wallets by default:
- MetaMask
- Rainbow
- Coinbase Wallet
- WalletConnect

**To customize**, modify `lib/wagmi.ts`:

```typescript
const config = getDefaultConfig({
  wallets: [
    // Add custom wallet groups
  ],
  // ...
});
```

## Sign-In Implementation

The template includes a "Connect Wallet" button in the header. After connection, users can:
- View their address/ENS name
- Sign messages (for authentication)
- Disconnect

### Sign-In with Ethereum (SIWE)

To add full authentication:

1. Install SIWE package:
   ```bash
   npm install siwe
   ```

2. Create API route (`app/api/siwe/route.ts`):
   ```typescript
   import { SiweMessage } from 'siwe';
   
   export async function POST(req: Request) {
     const { message, signature } = await req.json();
     // Verify signature
     // Create session
   }
   ```

3. Add sign-in flow to wallet connect component

### Reading On-Chain Data

Use wagmi hooks to read contract data:

```typescript
import { useReadContract } from 'wagmi';

const { data, isLoading } = useReadContract({
  address: '0x...',
  abi: contractABI,
  functionName: 'balanceOf',
  args: [userAddress],
});
```

## Styling Customization

RainbowKit theme matches your shadcn/ui design. Customize in `lib/wagmi.ts`:

```typescript
<RainbowKitProvider
  theme={darkTheme({
    accentColor: '#7b3ff2',
    accentColorForeground: 'white',
    borderRadius: 'medium',
  })}
>
```

Or use `lightTheme()` or `midnightTheme()`.

## Testing

Test wallet connection locally:
1. Run dev server: `npm run dev`
2. Connect with MetaMask or another wallet
3. Verify connection state persists across page reloads
4. Test on mobile (WalletConnect)

## Common Issues

**"Invalid Project ID" error**:
- Verify `NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID` is set
- Check `.env.local` is loaded (restart dev server)

**Wallet not connecting**:
- Ensure you're on a supported chain
- Check browser console for errors
- Try a different wallet

**Hydration errors**:
- Wrap wallet components with `'use client'` directive
- Ensure RainbowKitProvider is only in client components
