import "server-only"

export interface DemoAccount {
  role: string
  email: string
  password: string
  note: string
}

const ACCOUNTS: DemoAccount[] = [
  { role: "Super admin", email: "super@friday.app", password: "super123", note: "Runs the platform: all businesses" },
  { role: "Owner", email: "owner@friday.app", password: "owner123", note: "Friday Demo Store: full access" },
  { role: "Manager", email: "manager@friday.app", password: "manager123", note: "Downtown & Uptown outlets" },
  { role: "Staff", email: "staff@friday.app", password: "staff123", note: "Main Warehouse: sells, adds stock, rents out" },
  { role: "Staff (sell only)", email: "seller@friday.app", password: "staff123", note: "Main Warehouse: sells, can't add products" },
  { role: "Staff (products only)", email: "stocker@friday.app", password: "staff123", note: "Main Warehouse: adds products, can't sell" },
  { role: "Owner", email: "cafe@friday.app", password: "cafe1234", note: "Green Leaf Café: rentals switched off" },
  { role: "Owner", email: "urban@friday.app", password: "urban123", note: "Urban Party Rentals" },
]

/**
 * The click-to-fill logins on the login page, shown on the live site too so visitors can try the demo.
 *
 * This file is server-only, so the list reaches the browser only as rendered login-page content.
 */
export function demoAccounts(): DemoAccount[] {
  return ACCOUNTS
}
