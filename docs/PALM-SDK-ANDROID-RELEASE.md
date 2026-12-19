# Palm POS SDK em builds Android release

## Por que estas regras são necessárias

O Palm POS SDK inclui bibliotecas nativas que encontram classes e callbacks Java/Kotlin pelo nome (JNI). O R8, usado para reduzir e ofuscar builds release, não consegue inferir essas referências nativas. Sem regras de preservação, ele pode remover ou renomear callbacks; o aplicativo instala, mas a comunicação com o leitor pode falhar.

Os AARs Treeal Palm POS SDK 1.1.0, 1.2.0 e 1.3.0 auditados não incluem as regras JNI necessárias. Todo app que empacota esse SDK e habilita minificação precisa declarar as regras no aplicativo Android consumidor.

## Configuração necessária

Crie `android/app/proguard-rules.pro`:

```proguard
# As bibliotecas nativas PALM resolvem classes e callbacks Tencent por nome.
-keep class com.tencent.wxpayface.** { *; }
-keep class com.tencent.mars.xlog.** { *; }
-keep class com.tencent.palm.utils.XlogInit { *; }

```

O AAR também referencia anotações `javax.annotation`. Inclua a dependência `com.google.code.findbugs:jsr305:3.0.2` no módulo Android para que o R8 encontre esses tipos.

No `build.gradle` do módulo Android, inclua o arquivo no build `release`:

```groovy
android {
    buildTypes {
        release {
            minifyEnabled true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}

dependencies {
    implementation 'com.google.code.findbugs:jsr305:3.0.2'
}
```

Para `build.gradle.kts`, a configuração correspondente é:

```kotlin
android {
    buildTypes {
        release {
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

dependencies {
    implementation("com.google.code.findbugs:jsr305:3.0.2")
}
```

O exemplo de referência em [`code-samples/flutter/android/app`](../code-samples/flutter/android/app/) já inclui essas regras. Mantenha-as ao adaptar o exemplo ou ao trocar a versão do AAR.

## Diagnóstico que usa reflexão

Se o app consulta a presença do SDK com `Class.forName`, não grave nomes de classe como strings. O R8 pode atualizar referências de classe, mas não strings arbitrárias. Use referências tipadas para obter o nome que o compilador/R8 conhece:

```kotlin
libraryStatus(TreealPalmSdk::class.java.name)
libraryStatus(PalmManager::class.java.name)
```

Esse padrão já está no exemplo Flutter. A função de diagnóstico deve continuar separada da inicialização do leitor: encontrar as classes não confirma que o POS está conectado ou pronto para ler.

## Auditoria das jornadas deste repositório

Revisão estática em 19/12/2026:

| Projeto | Estado do R8 | Resultado |
| --- | --- | --- |
| Estacionamento, SUS e Catraca Flutter | Ativo no release | Regras JNI presentes; releases corrigidos mantêm as 87 classes JNI do Palm e as 3 classes Xlog verificadas no DEX. |
| Estacionamento e Catraca React Native | Desativado | Sem risco atual de remoção pelo R8; aplicar as regras acima antes de habilitar minificação. |
| SmartPOS | Desativado | Sem risco atual; aplicar as regras se o Palm POS SDK passar a ser minificado. |
| Mobile Android | SDK Mobile, não POS | Este conjunto de regras JNI do leitor POS não se aplica. |
| Treeal Updater | Não empacota o Palm POS SDK | Este conjunto de regras não se aplica. |
| Exemplo Flutter | R8 ativo no release | Protegido por este guia e pelas regras versionadas no exemplo. |
| Exemplos Java, Kotlin e React Native | Minificação desativada | Sem risco atual; usar as regras ao habilitar R8 com o SDK POS. |

O relatório de compilação de R8 e o arquivo `mapping.txt` ajudam a investigar minificação. A validação final do leitor ainda precisa ser feita no modelo de POS homologado, com a configuração USB exigida pelo fabricante; um build bem-sucedido não comprova a leitura física.
