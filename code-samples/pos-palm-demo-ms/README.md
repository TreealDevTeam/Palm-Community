# POS Palm Demo MS 8.0.0

Exemplo Android em Java com o SDK Treeal Palm POS 1.1.0 para leitura de palma e QR Code e cadastro no terminal ou por QR Code.

O pacote com.palm.pos.demo (versionCode 80000) instala um aplicativo separado do SmartPOS id.treeal.pos.demo. Use dados de teste.

## Como compilar

Extraia pos-palm-demo-ms-8.0.0-src.zip e abra a pasta no Android Studio com o SDK 34. Copie treeal.properties.example para treeal.properties e configure TREEAL_API_KEY e TREEAL_API_SECRET de teste. No Windows, execute gradlew.bat :app:assembleDebug.

O aplicativo incorpora as credenciais ao APK. Mantenha a compilação configurada em ambiente controlado. O ZIP não inclui chave de assinatura. Para uma release, configure a assinatura no Android Studio.

O app-release.apk inclui credenciais de demonstração que podem ser extraídas do aplicativo. Use apenas dados de teste.
