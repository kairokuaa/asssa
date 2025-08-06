# Prompt Templates Library

Koleksi template prompt untuk berbagai keperluan yang dapat digunakan dalam workflow n8n.

## 1. Creative Writing Prompts

### Cerita Pendek

```
Sebagai penulis kreatif yang berpengalaman, buatlah cerita pendek dengan tema [TEMA] yang memiliki karakter utama [KARAKTER]. Cerita harus memiliki konflik yang menarik dan resolusi yang memuaskan. Gunakan gaya naratif yang engaging dan deskripsi yang hidup.
```

### Blog Post

```
Tulis artikel blog yang informatif dan menarik tentang [TOPIK]. Targetkan untuk audience [TARGET_AUDIENCE]. Gunakan tone yang [TONE] dan sertakan tips praktis serta contoh nyata. Artikel harus SEO-friendly dengan struktur yang jelas.
```

## 2. Technical Prompts

### Code Review

```
Sebagai senior developer, review kode berikut dan berikan feedback konstruktif:
[KODE]
Fokus pada: best practices, performance, security, dan maintainability. Berikan saran perbaikan yang spesifik.
```

### Technical Documentation

```
Buat dokumentasi teknis yang komprehensif untuk [TEKNOLOGI/FITUR]. Dokumentasi harus mencakup:
- Overview dan tujuan
- Prerequisites
- Step-by-step implementation
- Code examples
- Troubleshooting guide
- Best practices
```

## 3. Marketing Prompts

### Product Description

```
Sebagai copywriter berpengalaman, buatlah deskripsi produk yang menarik untuk [NAMA_PRODUK]. Produk ini memiliki fitur utama [FITUR]. Target market adalah [TARGET_MARKET]. Fokus pada benefits, bukan hanya features. Gunakan persuasive language dan strong call-to-action.
```

### Social Media Content

```
Buat konten social media untuk platform [PLATFORM] tentang [TOPIK]. Konten harus engaging, shareable, dan sesuai dengan voice brand [BRAND]. Sertakan hashtag yang relevan dan call-to-action yang clear.
```

## 4. Educational Prompts

### Tutorial

```
Sebagai educator yang berpengalaman, buatlah tutorial step-by-step untuk [SKILL/TOPIK]. Tutorial harus:
- Mudah dipahami untuk pemula
- Menggunakan analogi dan contoh praktis
- Memiliki struktur yang logis
- Dilengkapi dengan tips dan best practices
- Menyertakan common mistakes yang harus dihindari
```

### Explanation

```
Jelaskan konsep [KONSEP] dengan cara yang mudah dipahami. Gunakan analogi dari kehidupan sehari-hari, berikan contoh konkret, dan breakdown menjadi komponen-komponen yang lebih simple. Target audience adalah [LEVEL_AUDIENCE].
```

## 5. Business Prompts

### Strategy Planning

```
Sebagai business strategist, buatlah rencana strategis untuk [BUSINESS_GOAL]. Analisis mencakup:
- Current situation analysis
- SWOT analysis
- Target market identification
- Action plan dengan timeline
- KPI dan success metrics
- Risk assessment dan mitigation
```

### Meeting Summary

```
Buatlah ringkasan meeting yang profesional dari notes berikut:
[MEETING_NOTES]
Format ringkasan:
- Key decisions made
- Action items dengan owner dan deadline
- Next steps
- Important discussions points
```

## 6. Creative Design Prompts

### UI/UX Design Brief

```
Sebagai UX designer, buatlah design brief untuk [APLIKASI/WEBSITE]. Brief harus mencakup:
- User personas dan their needs
- User journey mapping
- Key features dan functionality
- Design principles yang akan diterapkan
- Wireframe concepts
- Style guide recommendations
```

## Usage dalam n8n Workflow

Template ini dapat digunakan dalam node "Code" atau "Set" dengan cara:

1. **Dynamic Template Selection**:

```javascript
const templates = {
  creative: "Template creative writing...",
  technical: "Template technical...",
  // dst
};

const selectedTemplate = templates[promptType] || templates["general"];
```

2. **Parameter Replacement**:

```javascript
let prompt = template
  .replace("[TEMA]", userTheme)
  .replace("[KARAKTER]", userCharacter)
  .replace("[TARGET_AUDIENCE]", targetAudience);
```

3. **Conditional Enhancement**:

```javascript
if (creativityLevel > 0.8) {
  prompt += " Jadilah sangat kreatif dan inovatif.";
}
```

## Best Practices

1. **Clarity**: Gunakan instruksi yang jelas dan spesifik
2. **Context**: Berikan konteks yang cukup untuk AI memahami requirement
3. **Structure**: Gunakan format yang konsisten
4. **Flexibility**: Buat template yang dapat diadaptasi untuk berbagai use case
5. **Testing**: Test template dengan berbagai input untuk memastikan output yang konsisten
