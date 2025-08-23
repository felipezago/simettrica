# Tutorial Videos - Firebase Remote Config Setup

## Overview
This document explains how to configure Firebase Remote Config for the tutorial videos feature.

## Firebase Console Configuration

1. Go to Firebase Console → Remote Config
2. Add a new parameter with key: `tutorial_videos`
3. Set the default value as JSON:

```json
{
  "videos": [
    {
      "id": "intro_basico",
      "title": "Como Utilizar o Simettrica - Básico",
      "description": "Aprenda os primeiros passos para usar o aplicativo de simetria facial",
      "youtubeUrl": "https://youtube.com/shorts/YOUR_VIDEO_ID_1",
      "thumbnailUrl": "https://img.youtube.com/vi/YOUR_VIDEO_ID_1/maxresdefault.jpg",
      "targetAudience": ["regular", "ambassador"],
      "order": 1
    },
    {
      "id": "posicionamento_camera",
      "title": "Posicionamento Correto da Câmera",
      "description": "Dicas essenciais de como posicionar a câmera para melhor análise",
      "youtubeUrl": "https://youtube.com/shorts/YOUR_VIDEO_ID_2",
      "thumbnailUrl": "https://img.youtube.com/vi/YOUR_VIDEO_ID_2/maxresdefault.jpg",
      "targetAudience": ["regular", "ambassador"],
      "order": 2
    },
    {
      "id": "ferramentas_embaixadores",
      "title": "Ferramentas para Embaixadores",
      "description": "Como usar as ferramentas específicas para embaixadores do Simettrica",
      "youtubeUrl": "https://youtube.com/shorts/YOUR_VIDEO_ID_3",
      "thumbnailUrl": "https://img.youtube.com/vi/YOUR_VIDEO_ID_3/maxresdefault.jpg",
      "targetAudience": ["ambassador"],
      "order": 3
    },
    {
      "id": "tecnicas_avancadas",
      "title": "Técnicas Avançadas de Medição",
      "description": "Domine as técnicas mais avançadas para medições precisas",
      "youtubeUrl": "https://youtube.com/shorts/YOUR_VIDEO_ID_4",
      "thumbnailUrl": "https://img.youtube.com/vi/YOUR_VIDEO_ID_4/maxresdefault.jpg",
      "targetAudience": ["regular", "ambassador"],
      "order": 4
    }
  ]
}
```

## Video URL Format
- For YouTube Shorts: `https://youtube.com/shorts/VIDEO_ID`
- For regular YouTube videos: `https://youtube.com/watch?v=VIDEO_ID`
- Thumbnail URL: `https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg`

## Target Audience Options
- `"regular"`: Regular users/clients
- `"ambassador"`: Ambassador users
- `"admin"`: Admin users

## Adding New Videos
1. Add a new video object to the `videos` array
2. Set unique `id`
3. Add Portuguese title and description
4. Set the correct YouTube URL
5. Configure `targetAudience` array
6. Set appropriate `order` for display sequence
7. Publish the Remote Config changes

## Testing
- The app includes default videos that will be shown if Remote Config fails
- Changes in Remote Config are fetched automatically (with 1-hour minimum interval)
- Users can pull-to-refresh to force config update

## User Permission Filtering
The app automatically filters videos based on user permissions:
- **Regular users**: See videos with `"regular"` in `targetAudience`
- **Ambassadors**: See videos with `"ambassador"` in `targetAudience`
- **Admins**: See videos with `"admin"` in `targetAudience`

Videos can be shown to multiple user types by including multiple values in the `targetAudience` array.