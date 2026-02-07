# Personal Brand Site Builder

A Moltbot skill for scaffolding production-ready personal brand websites with Next.js, TypeScript, shadcn/ui, and Web3 integration.

## Features

- 🚀 **Complete Next.js starter** with TypeScript, shadcn/ui components, and Tailwind CSS
- 🔐 **Web3 wallet integration** via RainbowKit + wagmi (sign-in ready)
- 📄 **Pre-built sections**: About, Portfolio, Blog (Substack RSS), Contact, Social Links, Resume/CV, Case Studies
- 💰 **Optional token swap module** for creator coin integration (e.g., Zora)
- ☁️ **Vercel deployment config** included
- 🎨 **Clean, modern design** with customizable brand assets

## Installation

### As a Moltbot Skill

1. Download the `.skill` file
2. Place it in your Moltbot skills directory
3. The skill will be automatically loaded

### Manual Installation

Clone this repository and copy the skill directory to your Moltbot workspace:

```bash
git clone https://github.com/boilermolt/personal-brand-site.git
cp -r personal-brand-site ~/.clawdbot/skills/
```

## Usage

Once the skill is loaded, you can use it with Moltbot to scaffold a new personal brand site:

```bash
bash scripts/create-site.sh
```

The script will prompt you for:
- Project name
- Your name/brand
- Substack RSS feed URL (optional)
- Token contract address (optional, for swap feature)

## What Gets Created

The scaffold includes:

- **Next.js 14+ App Router** structure with TypeScript
- **Pre-configured pages**: Home, About, Portfolio, Blog, Contact, Resume, Case Studies
- **RainbowKit + wagmi** for Web3 wallet connection
- **shadcn/ui components** (Button, Card, Input, Label, Textarea)
- **Substack RSS integration** for blog posts
- **Tailwind CSS** with clean, modern styling
- **Vercel deployment config**

## Project Structure

```
your-site/
├── app/                  # Next.js app directory
│   ├── about/           # About page
│   ├── portfolio/       # Portfolio/projects
│   ├── blog/            # Blog (Substack RSS)
│   ├── contact/         # Contact form
│   ├── resume/          # Resume/CV
│   └── case-studies/    # Case studies
├── components/          # React components
│   ├── ui/             # shadcn/ui components
│   ├── layout/         # Layout components (Header, Footer)
│   └── providers.tsx   # Web3 providers
├── lib/                # Utilities
│   ├── config.ts       # Site configuration
│   ├── substack.ts     # RSS fetching
│   └── wagmi.ts        # Web3 config
└── public/             # Static assets
```

## Customization

After scaffolding, customize these key files:

- `lib/config.ts` - Site metadata, social links, navigation
- `app/about/page.tsx` - Your bio and story
- `app/portfolio/page.tsx` - Projects and work samples
- `app/resume/page.tsx` - Professional experience
- `app/globals.css` - Color scheme and design tokens
- `public/images/avatar.jpg` - Your brand avatar/logo

## Advanced Features

### Token Swap Integration

The skill includes an optional token swap module for integrating creator coin purchases directly into your site. See `references/TOKEN_SWAP.md` for complete setup instructions.

### Web3 Configuration

Customize wallet options, supported chains, and RainbowKit themes. See `references/WEB3.md` for details.

### Substack RSS Integration

Display your Substack posts with automatic RSS fetching. See `references/SUBSTACK.md` for configuration options.

### Deployment

Deploy to Vercel with one click. See `references/DEPLOYMENT.md` for full deployment guide including environment variables and custom domain setup.

## Development

After scaffolding your site:

```bash
cd your-site-name
npm install
npm run dev
```

Visit http://localhost:3000

## Requirements

- Node.js 18+
- npm or yarn
- (Optional) WalletConnect Project ID for Web3 features
- (Optional) Substack account for blog integration

## Dependencies

The scaffold includes:

- **Framework**: Next.js 14+
- **Styling**: Tailwind CSS + shadcn/ui
- **Web3**: RainbowKit + wagmi + viem
- **Forms**: React Hook Form + Zod validation
- **Icons**: Lucide React

## Documentation

Detailed guides are included in the `references/` directory:

- `DEPLOYMENT.md` - Vercel deployment guide
- `WEB3.md` - Web3 setup and customization
- `TOKEN_SWAP.md` - Token swap integration
- `SUBSTACK.md` - Blog RSS configuration

## Example Sites

This skill creates a foundation for building sites like:

- Personal portfolios
- Professional brand hubs
- Creator homepages with token integration
- Developer portfolios with Web3 features

## Contributing

This skill is part of the Moltbot ecosystem. Contributions welcome!

## License

MIT

## Support

For issues or questions:
- Check the reference docs in `references/`
- Visit [Moltbot docs](https://docs.molt.bot)
- Join [Moltbot Discord](https://discord.com/invite/clawd)

---

Built with ❤️ for the Moltbot community
