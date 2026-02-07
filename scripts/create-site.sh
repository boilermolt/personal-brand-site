#!/bin/bash
set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Personal Brand Site Builder        ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════╝${NC}"
echo

# Prompt for configuration
read -p "Project name (e.g., my-site): " PROJECT_NAME
read -p "Your name/brand (e.g., John Doe): " SITE_NAME
read -p "Substack username (optional, e.g., yourname): " SUBSTACK_USER
read -p "Token contract address (optional, for swap feature): " TOKEN_ADDRESS

# Set defaults
PROJECT_NAME=${PROJECT_NAME:-my-personal-site}
SITE_NAME=${SITE_NAME:-Your Name}
SUBSTACK_URL=""
if [ -n "$SUBSTACK_USER" ]; then
  SUBSTACK_URL="https://${SUBSTACK_USER}.substack.com/feed"
fi

echo
echo -e "${GREEN}Creating your personal brand site...${NC}"
echo

# Create Next.js app with TypeScript
npx create-next-app@latest "$PROJECT_NAME" \
  --typescript \
  --tailwind \
  --app \
  --no-src-dir \
  --import-alias "@/*" \
  --use-npm

cd "$PROJECT_NAME"

echo
echo -e "${BLUE}Installing dependencies...${NC}"

# Install additional dependencies
npm install @rainbow-me/rainbowkit wagmi viem@2.x @tanstack/react-query
npm install lucide-react react-hook-form zod @hookform/resolvers
npm install -D @types/node

# Install shadcn/ui
npx shadcn@latest init -y -d

# Add shadcn components
npx shadcn@latest add button card input label textarea

echo
echo -e "${BLUE}Setting up project structure...${NC}"

# Create directory structure
mkdir -p app/{about,portfolio,blog,contact,resume,case-studies}
mkdir -p components/{layout,sections,ui}
mkdir -p lib
mkdir -p public/images

# Create .env.local
cat > .env.local << EOF
# WalletConnect Project ID (get from https://cloud.walletconnect.com)
NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID=

# Site Configuration
NEXT_PUBLIC_SITE_NAME=$SITE_NAME
NEXT_PUBLIC_SITE_URL=https://yourdomain.com

# Substack RSS Feed
${SUBSTACK_URL:+NEXT_PUBLIC_SUBSTACK_FEED_URL=$SUBSTACK_URL}

# Token Swap (optional)
${TOKEN_ADDRESS:+NEXT_PUBLIC_TOKEN_CONTRACT_ADDRESS=$TOKEN_ADDRESS}
EOF

# Create site config
cat > lib/config.ts << 'EOF'
export const siteConfig = {
  name: process.env.NEXT_PUBLIC_SITE_NAME || 'Your Name',
  url: process.env.NEXT_PUBLIC_SITE_URL || 'https://yourdomain.com',
  description: 'Personal brand and portfolio site',
  links: {
    twitter: 'https://twitter.com/yourusername',
    github: 'https://github.com/yourusername',
    linkedin: 'https://linkedin.com/in/yourusername',
  },
  nav: [
    { label: 'About', href: '/about' },
    { label: 'Portfolio', href: '/portfolio' },
    { label: 'Blog', href: '/blog' },
    { label: 'Case Studies', href: '/case-studies' },
    { label: 'Resume', href: '/resume' },
    { label: 'Contact', href: '/contact' },
  ],
}
EOF

# Create wagmi config
cat > lib/wagmi.ts << 'EOF'
'use client'

import { getDefaultConfig } from '@rainbow-me/rainbowkit'
import { mainnet, polygon, optimism, arbitrum, base } from 'wagmi/chains'

export const config = getDefaultConfig({
  appName: process.env.NEXT_PUBLIC_SITE_NAME || 'Personal Site',
  projectId: process.env.NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID || '',
  chains: [mainnet, polygon, optimism, arbitrum, base],
  ssr: true,
})
EOF

# Create Substack utility
cat > lib/substack.ts << 'EOF'
export interface SubstackPost {
  title: string
  link: string
  pubDate: string
  description: string
  content: string
}

export async function getSubstackPosts(
  feedUrl: string,
  limit = 10
): Promise<SubstackPost[]> {
  try {
    const response = await fetch(feedUrl, { next: { revalidate: 3600 } })
    const xml = await response.text()
    
    // Simple XML parsing - in production, use a proper XML parser
    const items = xml.match(/<item>[\s\S]*?<\/item>/g) || []
    
    return items.slice(0, limit).map((item) => ({
      title: (item.match(/<title><!\[CDATA\[(.*?)\]\]><\/title>/) || [])[1] || '',
      link: (item.match(/<link>(.*?)<\/link>/) || [])[1] || '',
      pubDate: (item.match(/<pubDate>(.*?)<\/pubDate>/) || [])[1] || '',
      description: (item.match(/<description><!\[CDATA\[(.*?)\]\]><\/description>/) || [])[1] || '',
      content: (item.match(/<content:encoded><!\[CDATA\[(.*?)\]\]><\/content:encoded>/) || [])[1] || '',
    }))
  } catch (error) {
    console.error('Failed to fetch Substack posts:', error)
    return []
  }
}
EOF

# Create layout with RainbowKit providers
cat > app/layout.tsx << 'EOF'
import type { Metadata } from 'next'
import { Inter } from 'next/font/google'
import './globals.css'
import { Providers } from '@/components/providers'
import { Header } from '@/components/layout/header'
import { Footer } from '@/components/layout/footer'
import { siteConfig } from '@/lib/config'

const inter = Inter({ subsets: ['latin'] })

export const metadata: Metadata = {
  title: siteConfig.name,
  description: siteConfig.description,
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body className={inter.className}>
        <Providers>
          <div className="flex min-h-screen flex-col">
            <Header />
            <main className="flex-1">{children}</main>
            <Footer />
          </div>
        </Providers>
      </body>
    </html>
  )
}
EOF

# Create providers component
cat > components/providers.tsx << 'EOF'
'use client'

import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { WagmiProvider } from 'wagmi'
import { RainbowKitProvider } from '@rainbow-me/rainbowkit'
import { config } from '@/lib/wagmi'
import '@rainbow-me/rainbowkit/styles.css'
import { useState } from 'react'

export function Providers({ children }: { children: React.ReactNode }) {
  const [queryClient] = useState(() => new QueryClient())

  return (
    <WagmiProvider config={config}>
      <QueryClientProvider client={queryClient}>
        <RainbowKitProvider>
          {children}
        </RainbowKitProvider>
      </QueryClientProvider>
    </WagmiProvider>
  )
}
EOF

# Create header component
cat > components/layout/header.tsx << 'EOF'
'use client'

import Link from 'next/link'
import { ConnectButton } from '@rainbow-me/rainbowkit'
import { siteConfig } from '@/lib/config'

export function Header() {
  return (
    <header className="sticky top-0 z-50 w-full border-b bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/60">
      <div className="container flex h-16 items-center justify-between">
        <div className="flex gap-6 md:gap-10">
          <Link href="/" className="flex items-center space-x-2">
            <span className="font-bold">{siteConfig.name}</span>
          </Link>
          <nav className="hidden md:flex gap-6">
            {siteConfig.nav.map((item) => (
              <Link
                key={item.href}
                href={item.href}
                className="text-sm font-medium transition-colors hover:text-primary"
              >
                {item.label}
              </Link>
            ))}
          </nav>
        </div>
        <ConnectButton />
      </div>
    </header>
  )
}
EOF

# Create footer component
cat > components/layout/footer.tsx << 'EOF'
import Link from 'next/link'
import { siteConfig } from '@/lib/config'

export function Footer() {
  return (
    <footer className="border-t py-6 md:py-0">
      <div className="container flex flex-col items-center justify-between gap-4 md:h-24 md:flex-row">
        <p className="text-center text-sm leading-loose text-muted-foreground md:text-left">
          © {new Date().getFullYear()} {siteConfig.name}. All rights reserved.
        </p>
        <div className="flex gap-4">
          {Object.entries(siteConfig.links).map(([key, href]) => (
            <Link
              key={key}
              href={href}
              target="_blank"
              rel="noopener noreferrer"
              className="text-sm text-muted-foreground hover:text-primary"
            >
              {key.charAt(0).toUpperCase() + key.slice(1)}
            </Link>
          ))}
        </div>
      </div>
    </footer>
  )
}
EOF

# Create home page
cat > app/page.tsx << 'EOF'
import Link from 'next/link'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { siteConfig } from '@/lib/config'

export default function HomePage() {
  return (
    <div className="container py-12">
      <section className="space-y-6 pb-8 pt-6 md:pb-12 md:pt-10 lg:py-32">
        <div className="flex max-w-[64rem] flex-col items-center gap-4 text-center">
          <h1 className="text-3xl font-bold sm:text-5xl md:text-6xl lg:text-7xl">
            Welcome to {siteConfig.name}
          </h1>
          <p className="max-w-[42rem] leading-normal text-muted-foreground sm:text-xl sm:leading-8">
            {siteConfig.description}
          </p>
          <div className="flex gap-4">
            <Button asChild size="lg">
              <Link href="/about">About Me</Link>
            </Button>
            <Button asChild size="lg" variant="outline">
              <Link href="/portfolio">View Portfolio</Link>
            </Button>
          </div>
        </div>
      </section>
      
      <section className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
        <Card>
          <CardHeader>
            <CardTitle>Portfolio</CardTitle>
            <CardDescription>Check out my latest work</CardDescription>
          </CardHeader>
          <CardContent>
            <Button asChild variant="ghost">
              <Link href="/portfolio">View Projects →</Link>
            </Button>
          </CardContent>
        </Card>
        
        <Card>
          <CardHeader>
            <CardTitle>Blog</CardTitle>
            <CardDescription>Read my latest thoughts</CardDescription>
          </CardHeader>
          <CardContent>
            <Button asChild variant="ghost">
              <Link href="/blog">Read More →</Link>
            </Button>
          </CardContent>
        </Card>
        
        <Card>
          <CardHeader>
            <CardTitle>Contact</CardTitle>
            <CardDescription>Get in touch</CardDescription>
          </CardHeader>
          <CardContent>
            <Button asChild variant="ghost">
              <Link href="/contact">Contact Me →</Link>
            </Button>
          </CardContent>
        </Card>
      </section>
    </div>
  )
}
EOF

# Create about page
cat > app/about/page.tsx << 'EOF'
import { siteConfig } from '@/lib/config'

export default function AboutPage() {
  return (
    <div className="container max-w-4xl py-12">
      <h1 className="text-4xl font-bold mb-8">About {siteConfig.name}</h1>
      <div className="prose dark:prose-invert max-w-none">
        <p>
          Add your bio and story here. This is your chance to introduce yourself
          and share what makes you unique.
        </p>
        <h2>Background</h2>
        <p>Share your professional background and experience.</p>
        <h2>Skills</h2>
        <ul>
          <li>Skill 1</li>
          <li>Skill 2</li>
          <li>Skill 3</li>
        </ul>
        <h2>Interests</h2>
        <p>What drives you? What are you passionate about?</p>
      </div>
    </div>
  )
}
EOF

# Create portfolio page
cat > app/portfolio/page.tsx << 'EOF'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'

const projects = [
  {
    title: 'Project 1',
    description: 'Description of your first project',
    link: '#',
  },
  {
    title: 'Project 2',
    description: 'Description of your second project',
    link: '#',
  },
  {
    title: 'Project 3',
    description: 'Description of your third project',
    link: '#',
  },
]

export default function PortfolioPage() {
  return (
    <div className="container py-12">
      <h1 className="text-4xl font-bold mb-8">Portfolio</h1>
      <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
        {projects.map((project) => (
          <Card key={project.title}>
            <CardHeader>
              <CardTitle>{project.title}</CardTitle>
              <CardDescription>{project.description}</CardDescription>
            </CardHeader>
            <CardContent>
              <Button asChild variant="outline">
                <a href={project.link}>View Project →</a>
              </Button>
            </CardContent>
          </Card>
        ))}
      </div>
    </div>
  )
}
EOF

# Create blog page with Substack integration
cat > app/blog/page.tsx << 'EOF'
import { getSubstackPosts } from '@/lib/substack'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'

export const revalidate = 3600 // Revalidate every hour

export default async function BlogPage() {
  const feedUrl = process.env.NEXT_PUBLIC_SUBSTACK_FEED_URL
  const posts = feedUrl ? await getSubstackPosts(feedUrl, 20) : []

  return (
    <div className="container py-12">
      <h1 className="text-4xl font-bold mb-8">Blog</h1>
      
      {posts.length === 0 ? (
        <p className="text-muted-foreground">
          No posts yet. Configure your Substack feed URL in .env.local
        </p>
      ) : (
        <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {posts.map((post) => (
            <Card key={post.link}>
              <CardHeader>
                <CardTitle className="line-clamp-2">{post.title}</CardTitle>
                <CardDescription>
                  {new Date(post.pubDate).toLocaleDateString()}
                </CardDescription>
              </CardHeader>
              <CardContent>
                <p className="line-clamp-3 text-sm mb-4">{post.description}</p>
                <Button asChild variant="outline" size="sm">
                  <a href={post.link} target="_blank" rel="noopener noreferrer">
                    Read on Substack →
                  </a>
                </Button>
              </CardContent>
            </Card>
          ))}
        </div>
      )}
    </div>
  )
}
EOF

# Create contact page
cat > app/contact/page.tsx << 'EOF'
'use client'

import { useState } from 'react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Textarea } from '@/components/ui/textarea'
import { Label } from '@/components/ui/label'

export default function ContactPage() {
  const [submitted, setSubmitted] = useState(false)

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    // TODO: Implement form submission (e.g., via API route with Resend)
    setSubmitted(true)
  }

  return (
    <div className="container max-w-2xl py-12">
      <h1 className="text-4xl font-bold mb-8">Get in Touch</h1>
      
      {submitted ? (
        <div className="rounded-lg border p-6">
          <p className="text-lg">Thanks for reaching out! I'll get back to you soon.</p>
        </div>
      ) : (
        <form onSubmit={handleSubmit} className="space-y-6">
          <div>
            <Label htmlFor="name">Name</Label>
            <Input id="name" required />
          </div>
          
          <div>
            <Label htmlFor="email">Email</Label>
            <Input id="email" type="email" required />
          </div>
          
          <div>
            <Label htmlFor="message">Message</Label>
            <Textarea id="message" rows={6} required />
          </div>
          
          <Button type="submit" size="lg">Send Message</Button>
        </form>
      )}
    </div>
  )
}
EOF

# Create resume page
cat > app/resume/page.tsx << 'EOF'
import { Button } from '@/components/ui/button'

export default function ResumePage() {
  return (
    <div className="container max-w-4xl py-12">
      <div className="flex justify-between items-center mb-8">
        <h1 className="text-4xl font-bold">Resume</h1>
        <Button asChild>
          <a href="/resume.pdf" download>Download PDF</a>
        </Button>
      </div>
      
      <div className="prose dark:prose-invert max-w-none">
        <section className="mb-8">
          <h2>Experience</h2>
          <div className="mb-4">
            <h3>Job Title</h3>
            <p className="text-muted-foreground">Company Name • 2020 - Present</p>
            <ul>
              <li>Key achievement or responsibility</li>
              <li>Key achievement or responsibility</li>
            </ul>
          </div>
        </section>
        
        <section className="mb-8">
          <h2>Education</h2>
          <div className="mb-4">
            <h3>Degree Name</h3>
            <p className="text-muted-foreground">University Name • 2016 - 2020</p>
          </div>
        </section>
        
        <section>
          <h2>Skills</h2>
          <ul>
            <li>Skill category: Specific skills</li>
            <li>Skill category: Specific skills</li>
          </ul>
        </section>
      </div>
    </div>
  )
}
EOF

# Create case studies page
cat > app/case-studies/page.tsx << 'EOF'
export default function CaseStudiesPage() {
  return (
    <div className="container py-12">
      <h1 className="text-4xl font-bold mb-8">Case Studies</h1>
      <p className="text-muted-foreground">
        Detailed case studies coming soon. Share in-depth analyses of your projects here.
      </p>
    </div>
  )
}
EOF

# Copy avatar if it exists
SKILL_DIR=$(dirname "$(dirname "$0")")
if [ -f "$SKILL_DIR/assets/avatar.jpg" ]; then
  cp "$SKILL_DIR/assets/avatar.jpg" public/images/avatar.jpg
  echo -e "${GREEN}✓ Avatar copied to public/images/avatar.jpg${NC}"
fi

echo
echo -e "${GREEN}═══════════════════════════════════${NC}"
echo -e "${GREEN}✓ Site created successfully!${NC}"
echo -e "${GREEN}═══════════════════════════════════${NC}"
echo
echo -e "${YELLOW}Next steps:${NC}"
echo -e "1. cd $PROJECT_NAME"
echo -e "2. Get a WalletConnect Project ID: ${BLUE}https://cloud.walletconnect.com${NC}"
echo -e "3. Add it to ${BLUE}.env.local${NC}"
echo -e "4. Run ${BLUE}npm run dev${NC}"
echo -e "5. Visit ${BLUE}http://localhost:3000${NC}"
echo
echo -e "${YELLOW}Customize:${NC}"
echo -e "• Edit ${BLUE}lib/config.ts${NC} for site info and links"
echo -e "• Update ${BLUE}app/about/page.tsx${NC} with your bio"
echo -e "• Add projects to ${BLUE}app/portfolio/page.tsx${NC}"
echo -e "• Replace ${BLUE}public/images/avatar.jpg${NC} with your photo"
echo
echo -e "${YELLOW}Optional features:${NC}"
echo -e "• Token swap: See ${BLUE}references/TOKEN_SWAP.md${NC}"
echo -e "• Deploy: See ${BLUE}references/DEPLOYMENT.md${NC}"
echo
