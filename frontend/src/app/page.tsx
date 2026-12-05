import Image from "next/image"
import Link from "next/link"
import type { Metadata } from "next"
import {
  Activity,
  ArrowRight,
  Boxes,
  CalendarClock,
  Check,
  Database,
  LogIn,
  Repeat,
  ScanBarcode,
  ShieldCheck,
  ShoppingCart,
  Store,
  Truck,
  Users,
  Warehouse,
  X,
} from "lucide-react"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"

export const metadata: Metadata = {
  title: "Friday Inventory",
  description: "A multi-business inventory system: live stock across shops and warehouses, sales, purchases, rentals and delivery tracking.",
}

const CHIPS = [
  { icon: ScanBarcode, text: "Scan QR or barcode" },
  { icon: Warehouse, text: "Warehouses + shops" },
  { icon: ShoppingCart, text: "Sell, buy, deliver & rent" },
]

const STATS = [
  { value: "1", label: "live count per product, per location" },
  { value: "3", label: "team roles: owner, manager, staff" },
  { value: "11", label: "screens sharing the same data" },
  { value: "0", label: "logins needed to track an order" },
]

// Problem → solution, shown as before / with pairs.
const PROBLEMS = [
  {
    area: "Stock & shops",
    title: "Know what's on every shelf",
    before: ["Notebook says 12, shelf has 7", "Which branch has the red one?", "Phone the warehouse to ask"],
    text: "Every product has one live quantity in each warehouse and shop. A sale, a purchase or a transfer moves it at once, so the number on screen is the number on the shelf.",
    image: "/screenshots/friday-inventory.png",
    alt: "Stock levels across warehouses and shops",
  },
  {
    area: "Selling & buying",
    title: "Sell in seconds, with a receipt",
    before: ["Hand-written memo", "Profit worked out at month end", "Refunds nobody wrote down"],
    text: "A cart, cash, bKash/Nagad or card, and a receipt the customer opens from a link. Stock drops from the right location and profit is known on the spot.",
    image: "/screenshots/friday-pos.png",
    alt: "The sell screen with a cart and payment",
  },
  {
    area: "Owner & team",
    title: "See the whole business from one screen",
    before: ["Calls to each shop every evening", "What do we owe suppliers?", "Who changed this price?"],
    text: "The dashboard shows today's sales, profit, stock value, what you owe suppliers, and what needs attention: low stock, transfer requests, overdue rentals.",
    image: "/screenshots/friday-dashboard.png",
    alt: "The owner dashboard",
  },
]

const STEPS = [
  { title: "Set up the business", text: "The owner adds warehouses and shops, then creates logins for managers and staff." },
  { title: "Add products by scanning", text: "Quick Entry: scan a QR or barcode to add stock. An unknown code creates the product on the spot." },
  { title: "Move stock where it sells", text: "A shop requests stock, the warehouse sends it, the shop confirms what arrived." },
  { title: "Sell, deliver and rent", text: "Every sale, delivery and rental updates stock and money, and the owner sees it live." },
]

const TRANSFER = [
  { title: "The shop asks", status: "Requested", text: "Staff request 10 keyboards from the warehouse." },
  { title: "The warehouse sends", status: "In transit", text: "Stock leaves the warehouse count and is on its way." },
  { title: "The shop confirms", status: "Received", text: "Only 8 arrived? The 2 missing go back to the sender, logged." },
]

const FEATURES = [
  { icon: Boxes, title: "Stock in every location", text: "Live quantity per product per warehouse or shop, with low-stock alerts the owner sets." },
  { icon: ScanBarcode, title: "Quick Entry by scan", text: "Scan to add stock with a phone camera or a scanner, and print labels." },
  { icon: ShoppingCart, title: "Selling and receipts", text: "Cash, mobile or card, refunds, and shareable receipts." },
  { icon: Truck, title: "Orders and delivery", text: "Pending to delivered, with a tracking link for the client." },
  { icon: CalendarClock, title: "Rentals", text: "By day, week or month, or a fixed price, totalled from the dates." },
  { icon: Repeat, title: "Buying and transfers", text: "Supplier purchases, what you owe, returns, and transfers." },
  { icon: Users, title: "Roles and permissions", text: "The owner decides exactly what managers and staff may do." },
  { icon: Activity, title: "Activity log", text: "Every stock change, sale, refund and setting: who, what, when." },
]

const ROLES = [
  { initials: "OW", title: "Owner", text: "Sees everything, sets prices and permissions, and switches whole features on or off." },
  { initials: "MG", title: "Manager", text: "Runs day-to-day stock, purchases and transfers, within what the owner allows." },
  { initials: "ST", title: "Staff", text: "Sells, scans stock in and requests transfers for their own shop." },
]

const AUDIENCE = [
  { title: "Retail shops", text: "One or more branches selling over the counter.", tags: ["Electronics", "Stationery", "Clothing"] },
  { title: "Wholesale & distribution", text: "A warehouse that supplies shops and delivers to clients.", tags: ["Bulk stock", "Deliveries", "Supplier bills"] },
  { title: "Sell and rent", text: "Businesses that sell some items and rent out others.", tags: ["Event gear", "Tools", "Equipment"] },
]

const STACK = [
  { label: "Frontend", value: "Next.js 16 · TypeScript · Tailwind CSS · shadcn/ui" },
  { label: "Backend", value: "Django 6 · Django REST Framework · JWT" },
  { label: "Database", value: "PostgreSQL (or SQLite for local development)" },
]

const FAQ = [
  { q: "Who can create an account?", a: "There is no public sign-up. The platform admin creates a business with its owner's login, and the owner creates logins for the team." },
  { q: "Do I need a barcode scanner?", a: "No. A phone camera can scan QR and barcodes, and a USB scanner works too. You can also type a code by hand." },
  { q: "Can staff see cost prices and profit?", a: "Only if the owner allows it. Each permission is a switch on the owner's settings page." },
  { q: "Can one business see another's data?", a: "No. Every row belongs to a business, and the API checks that on every request." },
]

function Section({ id, eyebrow, title, sub, children, className = "" }: { id?: string; eyebrow?: string; title: string; sub?: string; children: React.ReactNode; className?: string }) {
  return (
    <section id={id} className={`scroll-mt-16 ${className}`}>
      <div className="mx-auto w-full max-w-6xl px-4 py-16 sm:py-24">
        <div className="mx-auto max-w-2xl text-center">
          {eyebrow && <p className="text-sm font-medium text-primary">{eyebrow}</p>}
          <h2 className="mt-2 text-3xl font-semibold tracking-tight sm:text-4xl">{title}</h2>
          {sub && <p className="mt-3 text-muted-foreground">{sub}</p>}
        </div>
        <div className="mt-12">{children}</div>
      </div>
    </section>
  )
}

function Shot({ src, alt, className = "" }: { src: string; alt: string; className?: string }) {
  return (
    <div className={`overflow-hidden rounded-xl border bg-card shadow-xl shadow-primary/5 ${className}`}>
      <Image src={src} alt={alt} width={2880} height={1800} className="h-auto w-full" />
    </div>
  )
}

export default function LandingPage() {
  return (
    <div className="flex min-h-svh flex-col bg-background">
      <header className="sticky top-0 z-20 border-b bg-background/80 backdrop-blur">
        <div className="mx-auto flex w-full max-w-6xl items-center justify-between px-4 py-3">
          <span className="flex items-center gap-2 font-semibold">
            <span className="flex size-8 items-center justify-center rounded-lg bg-primary text-primary-foreground">
              <Store className="size-4" />
            </span>
            Friday Inventory
          </span>
          <nav className="hidden items-center gap-6 text-sm text-muted-foreground md:flex">
            <a href="#problem" className="hover:text-foreground">Why</a>
            <a href="#how" className="hover:text-foreground">How it works</a>
            <a href="#features" className="hover:text-foreground">Features</a>
            <a href="#faq" className="hover:text-foreground">FAQ</a>
          </nav>
          <Button render={<Link href="/login" />} nativeButton={false}>
            <LogIn />
            Log in
          </Button>
        </div>
      </header>

      <main className="flex-1">
        {/* Hero */}
        <section className="relative overflow-hidden border-b">
          <div className="absolute inset-x-0 -top-40 mx-auto h-96 max-w-4xl rounded-full bg-primary/10 blur-3xl" />
          <div className="relative mx-auto w-full max-w-6xl px-4 pt-16 pb-12 text-center sm:pt-24">
            <Badge variant="outline" className="gap-1.5 bg-background">
              <span className="size-1.5 rounded-full bg-primary" />
              Inventory management system
            </Badge>
            <h1 className="mx-auto mt-5 max-w-4xl text-4xl font-semibold tracking-tight sm:text-6xl">
              Every product in every shop,
              <span className="block text-primary">counted and accounted for.</span>
            </h1>
            <p className="mx-auto mt-6 max-w-2xl text-lg text-muted-foreground">
              Stock, sales, purchases, transfers, deliveries and rentals across all your warehouses and shops, in one simple app your whole team can
              use.
            </p>
            <div className="mt-8 flex flex-wrap justify-center gap-3">
              <Button size="lg" className="h-11" render={<Link href="/login" />} nativeButton={false}>
                <LogIn />
                Log in to the app
              </Button>
              <Button size="lg" variant="outline" className="h-11" render={<Link href="#how" />} nativeButton={false}>
                See how it works
                <ArrowRight />
              </Button>
            </div>
            <ul className="mt-6 flex flex-wrap justify-center gap-x-6 gap-y-2 text-sm text-muted-foreground">
              {CHIPS.map(({ icon: Icon, text }) => (
                <li key={text} className="flex items-center gap-1.5">
                  <Icon className="size-4" />
                  {text}
                </li>
              ))}
            </ul>
            <Shot src="/screenshots/friday-dashboard.png" alt="The Friday Inventory dashboard" className="mx-auto mt-14 max-w-5xl" />
          </div>
        </section>

        {/* Stats */}
        <section className="border-b bg-muted/40">
          <dl className="mx-auto grid w-full max-w-6xl grid-cols-2 gap-6 px-4 py-10 lg:grid-cols-4">
            {STATS.map(({ value, label }) => (
              <div key={label} className="text-center">
                <dt className="text-4xl font-semibold tracking-tight text-primary">{value}</dt>
                <dd className="mt-1 text-sm text-muted-foreground">{label}</dd>
              </div>
            ))}
          </dl>
        </section>

        {/* Problem → solution */}
        <Section
          id="problem"
          eyebrow="Sound familiar?"
          title="More shops means more stock you can't see."
          sub="Notebooks, spreadsheets and phone calls stop working once you have a second location. Here is the before, and the same job with Friday."
        >
          <div className="space-y-20">
            {PROBLEMS.map((p, i) => (
              <div key={p.title} className="grid items-center gap-8 lg:grid-cols-2 lg:gap-12">
                <div className={i % 2 ? "lg:order-2" : ""}>
                  <Badge variant="secondary">{p.area}</Badge>
                  <h3 className="mt-3 text-2xl font-semibold tracking-tight">{p.title}</h3>
                  <div className="mt-5 rounded-xl border border-dashed border-destructive/40 bg-destructive/5 p-4">
                    <p className="text-xs font-medium tracking-wide text-destructive uppercase">Before</p>
                    <ul className="mt-2 space-y-1.5 text-sm">
                      {p.before.map((b) => (
                        <li key={b} className="flex items-center gap-2 text-muted-foreground">
                          <X className="size-4 shrink-0 text-destructive" />
                          {b}
                        </li>
                      ))}
                    </ul>
                  </div>
                  <div className="mt-3 rounded-xl border border-primary/30 bg-primary/5 p-4">
                    <p className="text-xs font-medium tracking-wide text-primary uppercase">With Friday</p>
                    <p className="mt-2 flex gap-2 text-sm">
                      <Check className="mt-0.5 size-4 shrink-0 text-primary" />
                      {p.text}
                    </p>
                  </div>
                </div>
                <Shot src={p.image} alt={p.alt} />
              </div>
            ))}
          </div>
        </Section>

        {/* How it works */}
        <Section
          id="how"
          eyebrow="How to use it"
          title="From first login to first sale."
          sub="Four steps. Each one is a page in the app."
          className="border-t bg-muted/40"
        >
          <ol className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            {STEPS.map(({ title, text }, i) => (
              <li key={title}>
                <Card className="h-full">
                  <CardHeader>
                    <span className="flex size-9 items-center justify-center rounded-full bg-primary text-sm font-semibold text-primary-foreground">
                      {i + 1}
                    </span>
                    <CardTitle className="mt-3 text-base">{title}</CardTitle>
                    <CardDescription>{text}</CardDescription>
                  </CardHeader>
                </Card>
              </li>
            ))}
          </ol>

          <div className="mt-16">
            <h3 className="text-center text-xl font-semibold tracking-tight">A transfer, start to finish</h3>
            <ol className="mt-8 grid gap-4 md:grid-cols-3">
              {TRANSFER.map(({ title, status, text }, i) => (
                <li key={title} className="relative rounded-xl border bg-card p-5">
                  <div className="flex items-center justify-between">
                    <span className="text-sm font-medium text-muted-foreground">Step {i + 1}</span>
                    <Badge variant={i === 2 ? "default" : "outline"}>{status}</Badge>
                  </div>
                  <p className="mt-3 font-semibold">{title}</p>
                  <p className="mt-1 text-sm text-muted-foreground">{text}</p>
                </li>
              ))}
            </ol>
          </div>
        </Section>

        {/* Features */}
        <Section
          id="features"
          eyebrow="The platform"
          title="Everything in step with everything else."
          sub="The owner can switch whole features off for their business."
          className="border-t"
        >
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            {FEATURES.map(({ icon: Icon, title, text }) => (
              <Card key={title} className="h-full">
                <CardHeader>
                  <span className="flex size-9 items-center justify-center rounded-lg bg-primary/10 text-primary">
                    <Icon className="size-4" />
                  </span>
                  <CardTitle className="mt-3 text-base">{title}</CardTitle>
                  <CardDescription>{text}</CardDescription>
                </CardHeader>
              </Card>
            ))}
          </div>
          <div className="mt-12 grid items-center gap-8 lg:grid-cols-2">
            <div>
              <h3 className="text-xl font-semibold tracking-tight">A receipt the customer keeps</h3>
              <p className="mt-2 text-muted-foreground">
                Every sale gets a printable receipt and a link to share by SMS or WhatsApp. Delivery orders get a tracking page the client opens without
                logging in.
              </p>
            </div>
            <Shot src="/screenshots/friday-receipt.png" alt="A shareable sale receipt" />
          </div>
        </Section>

        {/* Roles + audience */}
        <Section eyebrow="Built for your whole team" title="Three roles. One owner in control." className="border-t bg-muted/40">
          <div className="grid gap-4 md:grid-cols-3">
            {ROLES.map(({ initials, title, text }) => (
              <Card key={title}>
                <CardHeader>
                  <span className="flex size-10 items-center justify-center rounded-full bg-primary/10 text-sm font-semibold text-primary">{initials}</span>
                  <CardTitle className="mt-3 text-base">{title}</CardTitle>
                  <CardDescription>{text}</CardDescription>
                </CardHeader>
              </Card>
            ))}
          </div>
          <h3 className="mt-16 text-center text-xl font-semibold tracking-tight">Who it&apos;s for</h3>
          <div className="mt-8 grid gap-4 md:grid-cols-3">
            {AUDIENCE.map(({ title, text, tags }) => (
              <Card key={title}>
                <CardHeader>
                  <CardTitle className="text-base">{title}</CardTitle>
                  <CardDescription>{text}</CardDescription>
                </CardHeader>
                <CardContent className="flex flex-wrap gap-1.5">
                  {tags.map((t) => (
                    <Badge key={t} variant="secondary">
                      {t}
                    </Badge>
                  ))}
                </CardContent>
              </Card>
            ))}
          </div>
        </Section>

        {/* How it's built */}
        <Section eyebrow="Under the hood" title="How it's built." className="border-t">
          <div className="grid gap-6 lg:grid-cols-2">
            <Card>
              <CardHeader>
                <CardTitle className="flex items-center gap-2 text-base">
                  <Database className="size-4 text-primary" />
                  The stack
                </CardTitle>
                <CardDescription>A Next.js app in front of a Django REST API, each deployable on its own.</CardDescription>
              </CardHeader>
              <CardContent>
                <dl className="space-y-3 text-sm">
                  {STACK.map(({ label, value }) => (
                    <div key={label} className="flex flex-col gap-0.5 border-b pb-3 last:border-0 last:pb-0">
                      <dt className="text-xs font-medium tracking-wide text-muted-foreground uppercase">{label}</dt>
                      <dd className="font-medium">{value}</dd>
                    </div>
                  ))}
                </dl>
              </CardContent>
            </Card>
            <Card>
              <CardHeader>
                <CardTitle className="flex items-center gap-2 text-base">
                  <ShieldCheck className="size-4 text-primary" />
                  Secure by default
                </CardTitle>
                <CardDescription>
                  Short-lived access tokens are renewed from a refresh token, checked in the Next.js proxy before a page renders, and again by Django on
                  every API call. A business can never read another business&apos;s rows. A platform admin above it all creates businesses, suspends or
                  restores access, and approves deletion requests.
                </CardDescription>
              </CardHeader>
            </Card>
          </div>
        </Section>

        {/* FAQ */}
        <Section id="faq" eyebrow="Questions" title="Good to know." className="border-t bg-muted/40">
          <div className="mx-auto max-w-3xl divide-y rounded-xl border bg-card">
            {FAQ.map(({ q, a }) => (
              <details key={q} className="group p-5">
                <summary className="flex cursor-pointer list-none items-center justify-between gap-4 font-medium">
                  {q}
                  <ArrowRight className="size-4 shrink-0 transition-transform group-open:rotate-90" />
                </summary>
                <p className="mt-3 text-sm text-muted-foreground">{a}</p>
              </details>
            ))}
          </div>
        </Section>

        {/* Final CTA */}
        <section className="border-t">
          <div className="mx-auto w-full max-w-6xl px-4 py-16 sm:py-24">
            <div className="rounded-2xl bg-primary px-6 py-12 text-center text-primary-foreground sm:px-12">
              <h2 className="text-3xl font-semibold tracking-tight">Ready to have a look inside?</h2>
              <p className="mx-auto mt-3 max-w-xl opacity-90">Log in with the account you were given to see the whole app.</p>
              <Button size="lg" variant="secondary" className="mt-8 h-11" render={<Link href="/login" />} nativeButton={false}>
                <LogIn />
                Log in
              </Button>
            </div>
          </div>
        </section>
      </main>

      <footer className="border-t">
        <div className="mx-auto flex w-full max-w-6xl flex-wrap items-center justify-between gap-2 px-4 py-6 text-sm text-muted-foreground">
          <p>Friday Inventory</p>
          <p>Final year project</p>
        </div>
      </footer>
    </div>
  )
}
