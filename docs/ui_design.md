# UI Design System — Academic Quiz App

## 1. Color Palette (`lib/theme/app_theme.dart`)
- **Primary Blue**: `#0066CC` (`AppTheme.primaryBlue`)
- **Secondary Teal**: `#009688` (`AppTheme.secondaryTeal`)
- **Accent Orange**: `#FF9800` (`AppTheme.accentOrange`)
- **Light Background**: `#F5F5F5` (`AppTheme.lightBackground`)
- **Card Surface**: `#FFFFFF` (`AppTheme.lightSurface`)
- **Dark Mode Surface**: `#212121` (`AppTheme.darkBackground`)
- **Neutral Secondary Text**: `#475569` (`AppTheme.neutralText`)

### Question Category Gradients (`lib/widgets/category_card.dart`)
| Question Category | Gradient Colors | Icon |
| :--- | :--- | :--- |
| **Multiple Choice** | `#0066CC → #009688` (Deep Blue → Teal) | `Icons.checklist_rounded` |
| **True / False** | `#FF9800 → #FF5722` (Warm Orange → Coral) | `Icons.rule_rounded` |
| **Matching** | `#2E7D32 → #66BB6A` (Forest → Pastel Green) | `Icons.compare_arrows_rounded` |
| **Fill in the Blank** | `#6A1B9A → #AB47BC` (Deep → Soft Purple) | `Icons.edit_note_rounded` |
| **Short Answer** | `#00838F → #26C6DA` (Bright Teal → Cyan) | `Icons.short_text_rounded` |

## 2. Typography & Spacing Scale
- **Spacing (`AppSpacing`)**: `xs = 4dp`, `sm = 8dp`, `md = 12dp`, `lg = 16dp`, `xl = 24dp`.
- **Card Corner Radius**: `12dp` (`AppSpacing.cardRadius`), subtle elevation `2dp` (`shadowColor: 8% black`), minimum touch target `48dp`.
- **Type Hierarchy**:
  - `headlineMedium`: 24sp ExtraBold (`-0.4` tracking)
  - `titleLarge`: 20sp Bold
  - `titleMedium`: 16sp Bold
  - `bodyMedium`: 14sp Regular (`1.45` line height)
  - `bodySmall`: 12sp Regular (`#475569`)

## 3. Core Components & Interaction Guidelines
- **`CategoryCard`**: Gradient card (`12dp` radius) with white icon badge, question count pill, semantic accessibility label, subtle `AnimatedScale` (`1.02x`) and border/badge highlight when selected.
- **`CategoryFlowStepBar`**: Top step trail and `LinearProgressIndicator` showing current progression across `Dashboard → Category → Questions → Quiz → Results`.
- **`AnimatedValidationFeedback`**: Displays a scaling green check card on correct answers or a horizontal shake animation (`380ms`) with red X on incorrect answers.
- **`buildSmoothRoute`**: Fade + subtle horizontal slide (`260ms`) transitions between category, question list, question detail, and quiz screens.
- **Responsive Layout**: Reflows category cards from 1-column on phones (`< 600dp`), 2-column grid on tablets (`>= 600dp`), and 3-column grid on desktops (`>= 960dp`), alongside `NavigationBar` vs `NavigationRail`.
