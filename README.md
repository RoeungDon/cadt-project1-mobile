# cadt-project1-mobile — RTR Room tenant app (demo)

Flutter phone app for **tenants** of RTR Room, built for the CADT class demo (project 2).
It talks only to the **cadt-project1** demo server, which holds made-up data. No real tenant data is used here.

- Server: [cadt-project1](https://github.com/RoeungDon/cadt-project1) (Laravel 13 + Vue 3 + Docker)
- Copied from the private app `rtr_mobile`, with its own name and IDs (`kh.cadt.cadt_project1_mobile`), so both can sit on one emulator.

## Screens

Login (QR login card + phone) · Home · Invoices (pay by ABA KHQR, send receipt) · Water & electricity ·
Repairs (photo, urgent, approve the cost) · Deposit · Contract · Khmer / English.

## Run (Mac + Android emulator)

1. Start the demo server and fill it with demo data (see cadt-project1 `DEMO.md`):

```
cd ~/Projects/RTRroom && docker compose stop        # same ports as the demo
cd ~/Projects/cadt-project1 && docker compose up -d
docker compose exec laravel php artisan migrate --force
docker compose exec laravel php artisan rtr:demo
```

`rtr:demo` prints two tenant links like `http://localhost:5173/qr#XXXX…` with a phone number next to each.

2. Run the app:

```
cd ~/Projects/cadt-project1-mobile
flutter pub get
flutter test
flutter run            # or F5 in VS Code with the emulator selected
```

3. On the login screen tap **No camera? Paste the card link**, paste one of the links, type the phone number shown next to it, then **Sign in**.

The emulator reaches the Mac at `http://10.0.2.2:8000/api`. Another server:
`flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000/api`

## Server API used

| Method | Path | What |
|---|---|---|
| POST | `/api/mobile/tenant-login` | card code + phone → bearer token (90 days) |
| POST | `/api/mobile/logout` | ends this phone's token |
| GET | `/api/me` | the logged-in tenant |
| GET/POST/DELETE | `/api/portal/*` | home, invoices, proofs, meter readings, repairs, notice, deposit, contract |

Every `/api/portal/*` call only returns the logged-in tenant's own data (checked on the server).

## Safety

- Token kept in `flutter_secure_storage`, removed on logout or when the server answers 401.
- Login tries are limited on the server (5 a minute); a card locks after too many wrong phone numbers.
- Payment receipts only become **pending**; the owner confirms them on the web.
- `http://` is allowed in debug builds only (`android/app/src/debug/AndroidManifest.xml`).
