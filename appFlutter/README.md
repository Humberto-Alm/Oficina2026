# Roadify Logger

Aplicativo desenvolvido em **Flutter** para **coleta e registro de dados de sensores** (acelerômetro, giroscópio, GPS).  
O app permite configurar parâmetros de coleta, armazenar os dados localmente e exportá-los para análise posterior.  

---

##  Funcionalidades

- Coleta de dados: **acelerômetro**, **giroscópio** e **GPS**
- Captura de **fotos e vídeos**
- Armazenamento local dos dados
- Exibição e compartilhamento de arquivos registrados

---

## Estrutura do Projeto

````
Lib/
├── controllers/
│ ├── camera_controller.dart # Controla captura de fotos e vídeos
│ ├── config_controller.dart # Gerencia configurações do app (SharedPreferences)
│ ├── file_controller.dart # Manipula leitura e gravação de arquivos
│ └── sensor_controller.dart # Controla coleta de dados de sensores (acel, giroscópio, GPS)
│
├── l10n/
│ ├── app_en.arb # Traduções: Inglês
│ ├── app_es.arb # Traduções: Espanhol
│ └── app_pt.arb # Traduções: Português
│
├── models/
│ ├── config_model.dart # Modelo das configurações
│ ├── gps_data_model.dart # Modelo dos dados de GPS
│ └── sensordata_model.dart # Modelo dos dados de sensores
│
├── screens/
│ ├── camera_screen.dart # Tela da câmera
│ ├── config_screen.dart # Tela de configurações
│ ├── data_screen.dart # Tela de dados em tempo real
│ └── file_screen.dart # Tela de arquivos locais
│
├── services/ # Serviços auxiliares (logs, utilitários, etc.)
│
└── main.dart # Ponto de entrada do aplicativo
````
---

## Internacionalização (i18n)

O projeto utiliza o sistema nativo de **internacionalização do Flutter**, com arquivos `.arb` localizados em `lib/l10n/`.

### Idiomas disponíveis
- 🇧🇷 `app_pt.arb` — Português  
- 🇺🇸 `app_en.arb` — Inglês  
- 🇪🇸 `app_es.arb` — Espanhol  

### Gerar arquivos de tradução
Após alterar ou adicionar textos nos arquivos `.arb`, execute o comando abaixo no terminal:

```bash
flutter gen-l10n
```
___

## Executar o projeto
```
flutter pub get
flutter run
```

