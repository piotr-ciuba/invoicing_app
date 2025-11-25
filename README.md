# Invoicing App

A mobile application for invoice management built with Flutter. Enables adding, editing, and viewing invoices with attachments.

## Features

### Invoice Form
- Add and edit invoices with the following fields:
  - Invoice number
  - Contractor name
  - Net amount
  - VAT rate (0%, 7%, 23%)
  - Gross amount (automatically calculated)
  - Attachment (PDF or image)
- Automatic gross amount calculation when VAT rate changes
- Form field validation
- Support for PDF and image attachments

### Invoice List
- Clear view of all added invoices
- Search functionality for filtering by all fields
- Direct attachment preview from the list
- Edit existing invoices
- Filter invoices by session

### Data Storage
- Local invoice storage using Hive
- Data saved on the device and available offline
- Attachments stored in the application's document directory

## Technologies

- **Flutter** - Application framework
- **Riverpod** - State management
- **Hive** - Local NoSQL database
- **GoRouter** - Navigation and routing
- **file_picker** - File selection from device
- **syncfusion_flutter_pdfviewer** - PDF viewing

## Project Structure

```
lib/
├── core/
│   ├── theme/              # App theme configuration (colors, text styles)
│   ├── utils/              # Utility tools (formatters, validators)
│   ├── widgets/            # Shared widgets (empty state)
│   └── router/             # App routing configuration
├── features/
│   └── invoices/
│       ├── data/
│       │   ├── models/     # Data models (invoice, seed data)
│       │   └── services/   # Data operations (storage, file service)
│       └── presentation/
│           ├── providers/  # Riverpod state providers
│           ├── pages/      # Application screens
│           └── widgets/    # Feature-specific UI components
└── main.dart               # Application entry point
```

## Installation

### Requirements
- Flutter SDK (version 3.0 or newer)
- Dart SDK
- Android Studio / Xcode (for mobile platforms)

### Running

1. Clone the repository:
```bash
git clone https://github.com/piotr-ciuba/invoicing_app.git
cd invoicing_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the application:
```bash
flutter run
```

### APK Installation

Download the `invoicing_app.apk` file from the repository's root directory and install on an Android device.

## Architecture

The application uses clean architecture with layer separation:

- **Presentation Layer** - Views and UI components
- **Business Logic Layer** - Riverpod providers managing state
- **Data Layer** - Data models and CRUD operation services
- **Core Layer** - Shared tools, validators, and configuration

### State Management

The application uses Riverpod for state management:
- `invoiceListProvider` - List of all invoices
- `selectedInvoiceProvider` - Currently selected invoice
- `invoiceFormProvider` - Form state
- `searchQueryProvider` - Search query
- `sessionFilterProvider` - Session filter

## Implementation Details

### Validation
- All fields are required
- Net and gross amounts must be greater than zero
- Number format verification

### VAT Calculations
The gross amount is automatically calculated using the formula:
```
Gross amount = Net amount + (Net amount × VAT rate)
```

### Attachments
- Support for PDF files and images (PNG, JPG)
- PDF preview using Syncfusion PDF Viewer
- Image preview using native Image widget
- Files stored locally in the application directory

## UI/UX

The application uses Material Design 3 with a custom color theme:
- User-friendly interface
- Responsive design
- Intuitive navigation
- Clear forms with real-time validation
- Smooth transitions between screens

## Testing

The application includes sample data for testing functionality. To run the application with sample data, simply launch the app - sample invoices will be added automatically on first run.
