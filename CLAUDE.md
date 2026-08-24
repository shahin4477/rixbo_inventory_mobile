# Rixbo Inventory Mobile — Flutter Design Spec

> **IMPORTANT IMAGE RULE:** If a layout image/screenshot is provided, use it as **layout reference only**.
> All colors, sizes, and spacing must come from this spec — never from the image.

---

## 1. Design Tokens

```dart
import 'package:flutter/material.dart';

class AppColors {
  // Light
  static const bg        = Color(0xFFF5F5F3);
  static const surface   = Color(0xFFFFFFFF);
  static const ink       = Color(0xFF1A1C1E);
  static const ink2      = Color(0xFF595F66);
  static const ink3      = Color(0xFF8B9198);
  static const ph        = Color(0xFF9097A0);
  static const line      = Color(0xFFECECE9);
  static const line2     = Color(0xFFF0F0ED);
  static const chipLine  = Color(0xFFE6E6E2);
  static const iconSq    = Color(0xFFF2F2EF);
  static const fieldBg   = Color(0xFFFFFFFF);

  // Accent (default Royal Blue)
  static const accent    = Color(0xFF2B50E0);

  // Status
  static const amberInk  = Color(0xFF99650F);
  static const amberDot  = Color(0xFFC98A2B);
  static const amberBg   = Color(0x1FB47814);
  static const emInk     = Color(0xFF0B7A52);
  static const emDot     = Color(0xFF10A36B);
  static const emBg      = Color(0x1F059669);
  static const redInk    = Color(0xFFD1453B);

  // Customer group badges
  static const vipInk    = Color(0xFF1A8A52);
  static const retailInk = Color(0xFF2B6FDB);
  static const wsInk     = Color(0xFFB7831A);

  // Disabled
  static const disabledBg  = Color(0xFFE4E4E0);
  static const disabledInk = Color(0xFFA6ABB1);
}

class AppColorsDark {
  static const bg        = Color(0xFF0E1012);
  static const surface   = Color(0xFF1A1C1E);
  static const ink       = Color(0xFFF3F4F5);
  static const ink2      = Color(0xFFA9AFB6);
  static const ink3      = Color(0xFF7E848C);
  static const ph        = Color(0xFF6E747C);
  static const line      = Color(0x17FFFFFF);
  static const line2     = Color(0x12FFFFFF);
  static const iconSq    = Color(0xFF26292D);
  static const amberInk  = Color(0xFFE0A84A);
  static const emInk     = Color(0xFF3FCB92);
  static const vipInk    = Color(0xFF3FCB92);
  static const retailInk = Color(0xFF6FA0F5);
  static const wsInk     = Color(0xFFE0A84A);
}

class AppSpacing {
  static const gutter = 20.0;
  static const s4  = 4.0;
  static const s8  = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s18 = 18.0;
  static const s20 = 20.0;
}

class AppRadius {
  static const card   = 18.0;
  static const tile   = 16.0;
  static const field  = 13.0;
  static const chip   = 999.0;
  static const sheet  = 24.0;
  static const button = 15.0;
}
```

---

## 2. Typography — Inter (mono for IDs/SKUs/phone/account #)

| Role             | Size | Weight | Letter-spacing | Notes                    |
|------------------|------|--------|----------------|--------------------------|
| Screen title     | 30   | 700    | -0.8           | "Transfers", "Customers" |
| Section head     | 20   | 700    | -0.4           | sheet titles             |
| Row title        | 16   | 600    | -0.2           | card primary line        |
| Body             | 15   | 500/600| -0.1           | list rows, buttons       |
| Meta             | 13   | 500    | 0              | secondary line, chips    |
| Caption          | 12   | 500    | 0              | sub-meta, city           |
| Label (uppercase)| 11   | 600    | +0.4..0.6      | section labels, FROM/TO  |

```dart
class AppText {
  static const _f = 'Inter';
  static const title    = TextStyle(fontFamily:_f,fontSize:30,fontWeight:FontWeight.w700,letterSpacing:-0.8,color:AppColors.ink);
  static const rowTitle = TextStyle(fontFamily:_f,fontSize:16,fontWeight:FontWeight.w600,letterSpacing:-0.2,color:AppColors.ink);
  static const body     = TextStyle(fontFamily:_f,fontSize:15,fontWeight:FontWeight.w600,color:AppColors.ink);
  static const meta     = TextStyle(fontFamily:_f,fontSize:13,color:AppColors.ink3);
  static const label    = TextStyle(fontFamily:_f,fontSize:11,fontWeight:FontWeight.w600,letterSpacing:0.5,color:AppColors.ph);
  static const mono     = TextStyle(fontFamily:'monospace',fontSize:13,fontWeight:FontWeight.w600,color:AppColors.ink2);
}
```

> Numbers that must not jump (quantities, amounts): use `FontFeature.tabularFigures()`.

---

## 3. Component Specs (exact)

**Card (transfer / customer row)**
- `Container`: color `surface`, border `1px line`, radius `AppRadius.card` (18), padding `16`.
- Shadow: `BoxShadow(color: Color(0x0A101214), blurRadius: 22, offset: Offset(0,8))` + soft `0x0A` 1px.
- Gap between stacked cards: `12`.

**Status pill**
- Height `26`, padding H `10`, radius `999`. bg = status `*Bg`, text = status `*Ink`, 12/600.
- Leading `6px` dot in `*Dot` colour (in-transit/received). Received uses a check glyph instead of dot.

**Group badge (Vip/Retail/Wholesale)**
- Height `19`, padding H `8`, radius `999`, 1px border in group colour @ 40% alpha, bg group colour @ 8–14%, text group `*Ink` 11/600.

**Search field**
- Height `46`, radius `13`, bg `fieldBg`, 1px `line`, leading search icon in `ph`, placeholder `ph` 15.

**Filter chip**
- Height `32–34`, padding H `13–14`, radius `999`.
- Active: bg `ink`, text on-accent. Inactive: bg `surface`, 1px `chipLine`, text `ink2`.

**Primary button (CTA)**
- Height `54`, radius `15`, bg `accent`, text white 16/600.
- Shadow: `BoxShadow(color: Color(0x29101214), blurRadius: 24, offset: Offset(0,10))`.
- Disabled: bg `disabledBg`, text `disabledInk`, no shadow.

**Input field (forms)**
- Height `48–52`, radius `12–13`, bg `fieldBg`, 1px `line`.
- Focused: border `1.5px accent` + focus ring `BoxShadow(color: accent@10%, spreadRadius: 4)`.
- Required marker `*` in `redInk`.

**Bottom sheet**
- Top radius `24`, drag grip `38x5` radius 999 in muted grey, scrim `Color(0x66141618)` (light) / `0x8C000000` (dark).

**List section container**
- `surface` card, radius `16`, rows separated by `1px line2` inset dividers. Row height ~`48–52` (min tap 44).

**Timeline node (transfer detail)**
- Done: filled `accent` 18px circle w/ white check.
- Current: white fill, `2px accent` ring, + 4px accent halo.
- Pending: white fill, `2px pending` ring.
- Connector line 2px (`accent` for completed segment, `line` for future).

---

## 4. Screen Inventory & Navigation

Bottom tab bar (5 max): **Dashboard · POS · Stock Transfers · Customers · Menu(⋯)**.
Profile is NOT a tab — reach via header avatar or account card in Menu.

| # | Screen           | Key widgets |
|---|------------------|-------------|
| 0 | Login            | brand mark, 2 fields, focused-state, primary CTA, SSO, divider |
| 1 | Dashboard/List   | sticky blur header, 3 KPI tiles, filter chips, transfer cards, FAB |
| 2 | Transfer detail  | dark hero status card, 4-node timeline, item rows, sticky Confirm receipt |
| 3 | New transfer S1  | From (locked) → To selector → branch list, 3-seg stepper |
| 4 | New transfer S3  | route summary, item summary, note, Create |
| 5 | Customer list    | search, group chips, rows (avatar+name+badge+phone+limit+⋮), pagination |
| 6 | Customer detail  | avatar, 3 stat cards, contact rows, notes, Edit |
| 7 | Add/Edit sheet   | form fields, group selector, Create |
| 8 | Row options      | action sheet: View / Edit / Delete(red) / Cancel |
| 9 | Profile          | avatar, stat strip, Account group, Preferences (toggles), Sign out |
|10 | Menu hub         | account card, Operations grid, Catalog list, bottom bar |

---

## 5. HTML Design Doc — Exact Screen Patterns

> Source: **StockTransfer.dc.html** — these override section 3 wherever they differ. Match pixel-for-pixel.

### Sticky Blur Header (every screen)
```
top: 0; z-index: 8
padding: topSafeArea+14  20px  14px
background: rgba(245,245,243,0.82) light  /  rgba(14,16,18,0.82) dark
backdrop-filter: blur(16px) saturate(150%)
border-bottom: 1px solid line
```
Flutter: `ClipRect → BackdropFilter(ImageFilter.blur(16,16)) → Container(color: isDark ? Color(0xD00E1012) : Color(0xD1F5F5F3))`

### KPI Tile (Transfers list)
```
grid: 3-col, gap:10, outer-padding: 16px 20px 4px
tile: surface bg | 1px line border | radius 14 | padding 12 12 13
row:  7px circle dot (status colour)  +  10/600/UPPERCASE/+0.4/ink3 label
num:  26/700/letterSpacing:-0.7
```

### Transfer Card
```
surface bg | 1px line border | radius AppRadius.card(18) | padding 16
shadow: BoxShadow(color:0x0A101214, blur:2,  offset:(0,1))
      + BoxShadow(color:0x09101214, blur:22, offset:(0,8))
```
- **ID** top-left: `mono / 13 / 600 / ink2 / letterSpacing:+0.3`
- **Status pill** top-right: `h:26, hPad:10, radius:999`
  - In transit → `amberBg` + 6 px `amberDot` circle + `"In transit" 12/600/amberInk`
  - Received  → `emBg`    + check icon `emInk` size 11 + `"Received"  12/600/emInk`
- **Route row** `marginTop:14`: `From(flex:1)  ←dashed-arrow 24×12→  To(flex:1, end-align)`
  - Branch name: `16/600/-0.2/ink` | code: `12/mono/ink3`, marginTop 3
- **Progress bar** (in-transit only) `marginTop:15`: h:5, `track` bg, `accent` fill, radius 999
- **Footer** `borderTop:1px line2, marginTop+paddingTop:14`:
  - Left `13/ink2`: `"N items · N pallets"`
  - Right `13/600`: `amberInk` for ETA  /  `emInk` for received timestamp

### FAB — New Transfer button
```
sticky bottom z:9
gradient-fade: LinearGradient(topCenter→bottomCenter, [transparent, bg, bg], stops:[0, 0.55, 1])
padding: 18 20 30  | align: flex-end
button: h:52, radius:999, accent bg, white 15/600, icon+label gap:9
shadow: BoxShadow(color:0x33101214, blur:24, offset:(0,10))
      + BoxShadow(color:0x1F101214, blur:6,  offset:(0,2))
```

### Menu Hub · Frame 10
**Sticky header** contains both `"Menu"` title (30/700/-0.8) AND the search field. Has border-bottom.

**Account card** `radius:16, padding:14, 1px line border, shadow:0 1px 2px 0x04101214`
- Avatar: `46px circle, avatarBg (#1A1C1E light / #34383D dark), white 16/600/+0.3`
  - Online dot: `12px circle, emDot, border:2.5px solid surface, absolute bottom-right`
- Name: `16/600/-0.2/ink`
- Subtitle: `12.5px/ink3` — single line `"$role · View profile"`
- Right: small chevron `ink3`
- Tap → `Navigator.push ProfilePage`

**Operations grid** 3-col, gap:10; each cell:
- `radius:16, padding:15px 10px, 1px line border, shadow:0 1px 2px 0x04`
- Icon container `40×40, radius:12` — colours:

| Module | Container bg | Icon stroke |
|---|---|---|
| POS | `retailInk @ 8%` | `retailInk` |
| Stock Transfers | `accent @ 10%` | `accent` |
| Sales History | `iconSq` | `ink2` |
| Purchases | `iconSq` | `ink2` |
| Suppliers | `iconSq` | `ink2` |
| Damage & Wastage | `amberBg` | `amberInk` |

- Label: `12.5/600/-0.1/ink, textAlign:center, maxLines:2`

**Catalog list** — single `surface` card, `radius:16, padding:0 16, 1px line border, shadow:0 1px 2px 0x04`
- Each row: `padding:14 0, border-bottom:1px line2` (last row omits border)
- Left: SVG icon `20×20, ink2 stroke 1.6` | Middle: `15/600/ink flex:1` | Right: chevron `ink3`

### Transfer Detail · Frame 2
**Dark hero card** `margin:16 20 0, bg:heroBg(#1A1C1E), radius:20, padding:18`
- Status row: `8px accent circle (pulse animation)` + `"In transit" 14/600`
- `"ESTIMATED ARRIVAL"` label: `12/400/+0.2` muted
- Time: `27/700/-0.7` white
- Progress bar: `h:5, rgba(255,255,255,0.14)` track, `accent` fill
- Footer: `dispatched-time` / `N of N stages`, `11px` muted

**Timeline nodes** (inside route card `radius:18, padding:18`):
- Done: `18px accent circle` + white check SVG
- Current: `18px white fill, 2px accent border, box-shadow:0 0 0 4px accent@12%`
- Pending: `18px white fill, 2px #DADAD6 border`
- Connector line: `2px wide, accent` for completed / `#E6E6E2` for future

**Sticky CTA** `h:54, radius:15, accent bg, white 16/600, full-width`

### New Transfer Stepper · Frames 3–4
- Step progress bar: `h:4, radius:999, gap:6` — 3 segments, `accent` = done, `#E2E2DE` = pending
- Step labels `11/600/+0.3`: accent = current/done, `#B0B5BB` = pending
- From/To fields `radius:16, padding:14 16`
  - Active (To): `1.5px accent border, box-shadow:0 0 0 4px accent@10%`
  - Label: `11/600/+0.5` in `ph` (inactive) or `accent` (active)
  - Branch name: `16/600/-0.2`
- Branch list rows: `38×38 iconSq container, radius:10` + `15/600` name + `12/mono/ink3` code + `22px radio circle`

---

## 6. Behaviour Rules

- **RTL**: use `Directionality` + logical `EdgeInsetsDirectional`; mirror directional icons (route arrow, chevron, back, sign-out) — do NOT mirror IDs, numbers, or progress fill direction.
- **Dark mode**: drive via `ThemeMode` + `AppColorsDark` — every widget reads from theme, never a hardcoded hex.
- **Status is never colour-only**: always colour + label (+ icon) together for accessibility (WCAG).
- **Hit targets** ≥ 44px. **Body text** ≥ 13; row titles 15–16.
- **Tabular figures** on all quantities/amounts/ETAs.
- One reusable widget per component — screens compose them so spacing/colour stay identical everywhere.
- **No magic numbers** — every color from `AppColors`, every text style from `AppText`, every radius/space from `AppSpacing`/`AppRadius`.
