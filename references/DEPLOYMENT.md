# Deployment Guide

## Vercel Deployment (Recommended)

### One-Click Deploy

1. Push your code to GitHub
2. Visit [vercel.com](https://vercel.com)
3. Click "Import Project" and select your repository
4. Vercel auto-detects Next.js configuration
5. Click "Deploy"

### Environment Variables

Set these in Vercel dashboard (Settings → Environment Variables):

**Required:**
- `NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID` - Get from [cloud.walletconnect.com](https://cloud.walletconnect.com)

**Optional (if using contact form):**
- `RESEND_API_KEY` - For email delivery via Resend
- `CONTACT_EMAIL` - Your email to receive contact form submissions

**Optional (if using token swap):**
- `NEXT_PUBLIC_TOKEN_CONTRACT_ADDRESS` - Your creator coin contract address
- `NEXT_PUBLIC_SWAP_ROUTER_ADDRESS` - Uniswap/DEX router address

### Custom Domain

1. Go to Project Settings → Domains
2. Add your custom domain
3. Configure DNS records as shown
4. Wait for SSL certificate (automatic)

## Alternative Platforms

### Netlify

```bash
npm run build
# Deploy the .next folder
```

Add build settings:
- Build command: `npm run build`
- Publish directory: `.next`
- Node version: 20.x

### Self-Hosted

```bash
npm run build
npm start
```

Requires Node.js 18+ runtime. Use PM2 or similar for process management.

## Post-Deployment

- Test wallet connection on production domain
- Verify Substack RSS feed loads correctly
- Check contact form submissions
- Test token swap widget (if enabled)
- Monitor Vercel analytics and logs
