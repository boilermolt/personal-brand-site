# Substack RSS Integration

Display your Substack blog posts on your personal site using RSS feeds.

## RSS Feed URL

Your Substack RSS feed is located at:
```
https://yoursubstack.substack.com/feed
```

For your feed: `https://boiler.substack.com/feed`

## Implementation

The template includes a pre-built RSS fetching utility in `lib/substack.ts`.

### Fetch Posts

```typescript
// lib/substack.ts
export async function getSubstackPosts(feedUrl: string, limit = 10) {
  const response = await fetch(feedUrl);
  const xml = await response.text();
  
  // Parse XML RSS feed
  const parser = new DOMParser();
  const doc = parser.parseFromString(xml, 'text/xml');
  const items = Array.from(doc.querySelectorAll('item'));
  
  return items.slice(0, limit).map(item => ({
    title: item.querySelector('title')?.textContent || '',
    link: item.querySelector('link')?.textContent || '',
    pubDate: item.querySelector('pubDate')?.textContent || '',
    description: item.querySelector('description')?.textContent || '',
    content: item.querySelector('content\\:encoded')?.textContent || '',
  }));
}
```

### Display Posts

The blog page (`app/blog/page.tsx`) displays posts:

```typescript
import { getSubstackPosts } from '@/lib/substack';

export default async function BlogPage() {
  const posts = await getSubstackPosts(
    process.env.NEXT_PUBLIC_SUBSTACK_FEED_URL!,
    20 // Show 20 most recent posts
  );
  
  return (
    <div>
      <h1>Blog</h1>
      {posts.map(post => (
        <article key={post.link}>
          <h2>{post.title}</h2>
          <time>{new Date(post.pubDate).toLocaleDateString()}</time>
          <p>{post.description}</p>
          <a href={post.link}>Read on Substack →</a>
        </article>
      ))}
    </div>
  );
}
```

## Configuration

Set your Substack feed URL in `.env.local`:

```bash
NEXT_PUBLIC_SUBSTACK_FEED_URL=https://boiler.substack.com/feed
```

Or hardcode in `lib/config.ts`:

```typescript
export const config = {
  substackFeedUrl: 'https://boiler.substack.com/feed',
};
```

## Caching

RSS feeds can be cached to improve performance:

### Next.js App Router Caching

```typescript
export const revalidate = 3600; // Revalidate every hour

export default async function BlogPage() {
  const posts = await getSubstackPosts(feedUrl);
  // ...
}
```

### API Route with Cache

```typescript
// app/api/blog/route.ts
export async function GET() {
  const posts = await getSubstackPosts(feedUrl);
  
  return Response.json(posts, {
    headers: {
      'Cache-Control': 'public, s-maxage=3600, stale-while-revalidate=86400',
    },
  });
}
```

## Display Options

### Card Grid Layout

```typescript
<div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
  {posts.map(post => (
    <Card key={post.link}>
      <CardHeader>
        <CardTitle>{post.title}</CardTitle>
        <CardDescription>{formatDate(post.pubDate)}</CardDescription>
      </CardHeader>
      <CardContent>
        <p className="line-clamp-3">{post.description}</p>
      </CardContent>
      <CardFooter>
        <Button asChild variant="ghost">
          <a href={post.link}>Read More →</a>
        </Button>
      </CardFooter>
    </Card>
  ))}
</div>
```

### List View

```typescript
<div className="space-y-8">
  {posts.map(post => (
    <article key={post.link} className="border-b pb-8">
      <h2 className="text-2xl font-bold mb-2">
        <a href={post.link} className="hover:underline">
          {post.title}
        </a>
      </h2>
      <time className="text-sm text-muted-foreground">
        {formatDate(post.pubDate)}
      </time>
      <p className="mt-4">{post.description}</p>
    </article>
  ))}
</div>
```

### Featured Post + Grid

```typescript
const [featured, ...rest] = posts;

<div>
  {/* Featured post - large */}
  <article className="mb-12">
    <h2 className="text-4xl font-bold">{featured.title}</h2>
    <p className="mt-4 text-lg">{featured.description}</p>
    <Button asChild className="mt-6">
      <a href={featured.link}>Read More</a>
    </Button>
  </article>
  
  {/* Rest - grid */}
  <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
    {rest.map(post => (/* Card */))}
  </div>
</div>
```

## Excerpt Length

Truncate long descriptions:

```typescript
function truncate(text: string, maxLength: number) {
  if (text.length <= maxLength) return text;
  return text.slice(0, maxLength).trim() + '...';
}

<p>{truncate(post.description, 150)}</p>
```

## Image Extraction

Extract first image from content for thumbnails:

```typescript
function extractFirstImage(content: string): string | null {
  const match = content.match(/<img[^>]+src="([^">]+)"/);
  return match ? match[1] : null;
}

const imageUrl = extractFirstImage(post.content);
{imageUrl && <img src={imageUrl} alt={post.title} />}
```

## SEO Metadata

Add metadata for better SEO:

```typescript
export async function generateMetadata() {
  return {
    title: 'Blog - Your Name',
    description: 'Read my latest thoughts and articles',
    openGraph: {
      title: 'Blog',
      images: ['/og-blog.png'],
    },
  };
}
```

## Subscribe Widget

Add a Substack subscribe button:

```typescript
<div className="mt-12 p-6 border rounded-lg bg-muted">
  <h3 className="text-xl font-bold mb-2">Subscribe to my newsletter</h3>
  <p className="mb-4">Get new posts delivered directly to your inbox.</p>
  <Button asChild>
    <a href="https://boiler.substack.com/subscribe">
      Subscribe on Substack
    </a>
  </Button>
</div>
```

## Error Handling

Handle RSS fetch errors gracefully:

```typescript
export default async function BlogPage() {
  let posts = [];
  
  try {
    posts = await getSubstackPosts(feedUrl);
  } catch (error) {
    console.error('Failed to fetch Substack posts:', error);
  }
  
  return (
    <div>
      {posts.length === 0 ? (
        <p>No posts available. Check back soon!</p>
      ) : (
        // Display posts
      )}
    </div>
  );
}
```

## Alternative: Client-Side Fetching

For dynamic updates without page reload:

```typescript
'use client';

import { useEffect, useState } from 'react';

export function BlogFeed() {
  const [posts, setPosts] = useState([]);
  const [loading, setLoading] = useState(true);
  
  useEffect(() => {
    fetch('/api/blog')
      .then(res => res.json())
      .then(setPosts)
      .finally(() => setLoading(false));
  }, []);
  
  if (loading) return <div>Loading...</div>;
  
  return (/* Display posts */);
}
```
