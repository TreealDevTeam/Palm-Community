package com.treeal.palmterminal.kotlin

import android.animation.ValueAnimator
import android.app.Activity
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.Drawable
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.os.CountDownTimer
import android.text.InputFilter
import android.text.InputType
import android.text.TextUtils
import android.text.TextWatcher
import android.text.Editable
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsController
import android.view.animation.AccelerateDecelerateInterpolator
import android.widget.Button
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class MainActivity : Activity() {
    private enum class Screen { START, OPTIONS, SCAN, QR, LOADING, FORM, SUCCESS, DONE, NOT_ENROLLED, ERROR, ENROLLMENT_ERROR, SETTINGS, SYSTEM, READ_QR }
    private val dark = Color.rgb(14, 32, 16)
    private val green = Color.rgb(32, 50, 36)
    private val ink = Color.rgb(82, 78, 105)
    private val white = Color.WHITE
    private val surface = Color.rgb(245, 245, 245)
    private val muted = Color.rgb(239, 238, 242)
    private val yellow = Color.rgb(231, 218, 16)
    private val red = Color.rgb(222, 0, 0)
    private val displayFont by lazy { font("ClashDisplay-Semibold") }
    private val regular by lazy { font("ClashGrotesk-400") }
    private val semibold by lazy { font("ClashGrotesk-600") }

    private lateinit var reader: PalmReader
    private lateinit var root: FrameLayout
    private var screen = Screen.START
    private var composedScreen: Screen? = null
    private var english = false
    private var phase = "starting"
    private var identity: Identity? = null
    private var detail: PalmResult? = null
    private var detailError: String? = null
    private var name = ""
    private var email = ""
    private var phone = ""
    private var deadline = 0L
    private var timer: CountDownTimer? = null
    private var palmAnimator: ValueAnimator? = null
    private var scale = 1f
    private val artwork = mutableMapOf<String, Drawable.ConstantState>()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        reader = PalmReader(applicationContext)
        english = savedInstanceState?.getBoolean("english") ?: false
        root = FrameLayout(this)
        setContentView(root)
        hideBars()
        root.addOnLayoutChangeListener(object : View.OnLayoutChangeListener {
            override fun onLayoutChange(view: View, left: Int, top: Int, right: Int, bottom: Int, oldLeft: Int, oldTop: Int, oldRight: Int, oldBottom: Int) {
                if (right <= left || bottom <= top) return
                root.removeOnLayoutChangeListener(this)
                root.post { render() }
            }
        })
        if (android.os.Build.VERSION.SDK_INT >= 33) {
            onBackInvokedDispatcher.registerOnBackInvokedCallback(
                android.window.OnBackInvokedDispatcher.PRIORITY_DEFAULT, ::navigateBack
            )
        }
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        root.post { render() }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putBoolean("english", english)
        super.onSaveInstanceState(outState)
    }

    override fun onDestroy() {
        palmAnimator?.cancel()
        timer?.cancel()
        reader.cancel()
        super.onDestroy()
    }

    @Suppress("DEPRECATION")
    override fun onBackPressed() = navigateBack()

    private fun navigateBack() {
        when (screen) {
            Screen.START -> finish()
            Screen.FORM -> show(Screen.OPTIONS)
            Screen.SYSTEM, Screen.READ_QR -> {
                reader.cancel()
                detail = null
                detailError = null
                show(Screen.SETTINGS)
            }
            Screen.SCAN, Screen.LOADING, Screen.QR -> cancel()
            else -> show(Screen.START)
        }
    }

    @Suppress("DEPRECATION")
    private fun hideBars() {
        if (android.os.Build.VERSION.SDK_INT >= 30) {
            window.insetsController?.apply {
                hide(WindowInsets.Type.systemBars())
                systemBarsBehavior = WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            }
        } else {
            window.decorView.systemUiVisibility = 5894
        }
    }

    private fun t(pt: String, en: String) = if (english) en else pt
    private fun u(value: Int) = (value * scale).toInt().coerceAtLeast(1)
    private fun font(name: String) = Typeface.createFromAsset(assets, "fonts/$name.ttf")
    private fun shape(color: Int, radius: Int, stroke: Int? = null) = GradientDrawable().apply {
        setColor(color)
        cornerRadius = u(radius).toFloat()
        stroke?.let { setStroke(1, it) }
    }

    private fun label(text: String, size: Int, color: Int, type: Typeface = regular) = TextView(this).apply {
        this.text = text
        setTextSize(TypedValue.COMPLEX_UNIT_PX, u(size).toFloat())
        setTextColor(color)
        typeface = type
        includeFontPadding = false
        gravity = Gravity.CENTER
    }

    private fun art(file: String): ImageView = ImageView(this).apply {
        val cached = artwork[file]?.newDrawable(resources)
        setImageDrawable(cached ?: assets.open("art/$file.png").use {
            Drawable.createFromStream(it, file)?.also { drawable ->
                drawable.constantState?.let { state -> artwork[file] = state }
            }
        })
        scaleType = ImageView.ScaleType.FIT_CENTER
    }

    private fun column() = LinearLayout(this).apply {
        orientation = LinearLayout.VERTICAL
        gravity = Gravity.CENTER_HORIZONTAL
    }

    private fun LinearLayout.add(item: View, width: Int = -1, height: Int = -2, gap: Int = 0) {
        addView(item, LinearLayout.LayoutParams(if (width < 0) width else u(width), if (height < 0) height else u(height)).apply {
            if (gap > 0) topMargin = u(gap)
        })
    }

    private fun FrameLayout.place(item: View, width: Int, height: Int, gravity: Int, offset: Int = 0) {
        addView(item, FrameLayout.LayoutParams(if (width < 0) width else u(width), if (height < 0) height else u(height), gravity).apply {
            if (gravity and Gravity.VERTICAL_GRAVITY_MASK == Gravity.BOTTOM) bottomMargin = u(offset)
            else if (offset != 0) topMargin = (offset * scale).toInt()
        })
    }

    private fun button(title: String, fill: Int, color: Int, border: Int? = null, onClick: () -> Unit) =
        Button(this).apply {
            text = title
            isAllCaps = false
            setTextSize(TypedValue.COMPLEX_UNIT_PX, u(24).toFloat())
            typeface = semibold
            setTextColor(color)
            background = shape(fill, 12, border)
            setPadding(u(12), 0, u(12), 0)
            minimumHeight = 0
            minHeight = 0
            setOnClickListener { onClick() }
        }

    private fun show(destination: Screen) {
        screen = destination
        if (destination == Screen.START) identity = null
        deadline = when (destination) {
            Screen.FORM -> android.os.SystemClock.elapsedRealtime() + 40_000
            Screen.SUCCESS, Screen.DONE, Screen.NOT_ENROLLED, Screen.ERROR, Screen.ENROLLMENT_ERROR ->
                android.os.SystemClock.elapsedRealtime() + 5_000
            else -> 0
        }
        render()
    }

    private fun render() {
        if (root.width == 0 || root.height == 0) return
        timer?.cancel()
        palmAnimator?.cancel()
        scale = minOf(root.width / 720f, root.height / 1100f, resources.displayMetrics.density)
        root.removeAllViews()
        val kiosk = screen in setOf(Screen.START, Screen.OPTIONS, Screen.SCAN, Screen.QR, Screen.LOADING)
        root.setBackgroundColor(if (kiosk) dark else surface)
        val enter = composedScreen != screen && ValueAnimator.areAnimatorsEnabled()
        composedScreen = screen
        when (screen) {
            Screen.START, Screen.OPTIONS, Screen.SCAN, Screen.QR, Screen.LOADING -> renderKiosk(enter)
            Screen.FORM, Screen.SUCCESS, Screen.DONE -> renderIdentity()
            Screen.NOT_ENROLLED, Screen.ERROR, Screen.ENROLLMENT_ERROR -> renderFailure()
            Screen.SETTINGS, Screen.SYSTEM, Screen.READ_QR -> renderSettings()
        }
    }

    private fun slideIn(view: View, offset: Int) {
        view.translationY = offset * scale
        view.animate().translationY(0f).setDuration(400L).start()
    }

    private fun renderKiosk(enter: Boolean) {
        val start = screen == Screen.START
        val options = screen == Screen.OPTIONS
        val loading = screen == Screen.LOADING && phase != "palm"
        val qr = screen == Screen.QR && phase == "qr"
        val scanning = !start && !options && !loading
        val (title, description) = when {
            start -> t("Bem-vindo ao Palm Terminal", "Welcome to Palm Terminal") to t("Para iniciar, escolha uma das opções abaixo:", "Choose an option below to get started:")
            options -> t("Novo registro", "New registration") to t("Aqui você associa uma biometria aos dados de um novo usuário", "Link a palm scan to a new user.")
            loading -> t("Cadastrando...", "Registering...") to t("Por favor, aguarde alguns segundos enquanto efetuamos o registro.", "Please wait while we complete registration.")
            qr -> t("Leia o QR Code no celular", "Scan the QR code on your phone") to t("Mantenha esta tela aberta até a conclusão.", "Keep this screen open until registration is complete.")
            else -> t("Posicione sua mão", "Position your hand") to t("Centralize sua palma de acordo com o leitor biométrico no topo do dispositivo (círculo verde).", "Center your palm over the biometric reader at the top of the device (green circle).")
        }
        val copy = column().apply {
            add(label(title, if (start) 36 else 48, white, displayFont))
            add(label(description, 24, white), gap = 6)
        }
        if (start) {
            val header = FrameLayout(this).apply {
                place(art("logo_treeal_white"), 172, 32, Gravity.CENTER)
                val settings = art("settings").apply {
                    contentDescription = t("Configurações", "Settings")
                    setOnClickListener { show(Screen.SETTINGS) }
                }
                place(settings, 48, 48, Gravity.END or Gravity.CENTER_VERTICAL)
            }
            root.place(header, 640, 48, Gravity.TOP or Gravity.CENTER_HORIZONTAL, 72)
            if (enter) slideIn(header, -120)
        } else if (!loading) {
            root.place(copy, 640, -2, Gravity.TOP or Gravity.CENTER_HORIZONTAL, 78)
            if (enter) slideIn(copy, -201)
        }
        val illustration = if (qr) art("qr_registration_instruction") else palmArt(scanning)
        if (loading) {
            val center = column().apply {
                illustration.alpha = 0.3f
                add(illustration, 320, 320)
                add(copy, gap = 56)
            }
            root.place(center, 640, -2, Gravity.CENTER)
        } else {
            illustration.alpha = if (scanning) 1f else if (enter) 0f else 0.3f
            if (enter && !scanning) illustration.animate().alpha(0.3f).setDuration(1201L).start()
            root.place(illustration, 320, 320, Gravity.CENTER, if (start) -132 else if (options) -97 else 4)
        }
        val footer = column()
        if (start) footer.add(copy)
        if (options) footer.add(label(t("Escolha uma das vias de cadastro abaixo:", "Choose a registration method below:"), 24, white))
        if (start || options) {
            val row = LinearLayout(this).apply { gravity = Gravity.CENTER }
            if (start) {
                row.addView(tile(t("Escanear palma", "Scan palm"), "scan_palm") { operate(PalmOperation.READ) })
                row.addView(tile(t("Novo registro", "New registration"), "new_record") { show(Screen.OPTIONS) })
            } else {
                row.addView(tile(t("Dispositivo", "Device"), "concierge") { show(Screen.FORM) })
                row.addView(tile("Qr Code", "qr_code") { operate(PalmOperation.QR) })
            }
            footer.add(row, gap = if (start) 56 else 32)
        }
        if (!start) {
            footer.add(button(t("Cancelar", "Cancel"), Color.TRANSPARENT, white, white) {
                if (options) show(Screen.START) else cancel()
            }, if (options) 504 else 640, 72, gap = if (options) 32 else 0)
        }
        root.place(footer, 640, -2, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL, if (start) 73 else 69)
        if (enter) slideIn(footer, if (start) 366 else 193)
    }

    private fun tile(title: String, icon: String, click: () -> Unit) = column().apply {
        layoutParams = LinearLayout.LayoutParams(u(240), u(160)).apply { setMargins(u(12), 0, u(12), 0) }
        gravity = Gravity.CENTER
        background = shape(white, 12)
        contentDescription = title
        add(art(icon), 40, 40)
        add(label(title, 24, green, semibold), gap = 12)
        setOnClickListener { click() }
    }

    private fun palmArt(scan: Boolean) = FrameLayout(this).apply {
        val glow = art("hand_ring_glow")
        val dash = art("hand_ring_dashed")
        val arcs = art("hand_rings")
        if (scan) listOf(glow, dash, arcs).forEach { it.alpha = 0.3f }
        place(glow, 320, 320, Gravity.CENTER)
        place(dash, 291, 291, Gravity.CENTER)
        place(arcs, 320, 320, Gravity.CENTER)
        val hand = art(if (scan) "hand_print_scan" else "hand_print")
        if (scan) hand.scaleX = -1f
        place(hand, 160, 190, Gravity.CENTER)
        val vertical = View(context)
        val horizontal = View(context)
        if (scan) {
            place(vertical, 1, 320, Gravity.CENTER)
            place(horizontal, 320, 1, Gravity.CENTER)
        }
        val light = Color.rgb(247, 245, 212)
        val deep = Color.rgb(15, 108, 19)
        val colors = android.animation.ArgbEvaluator()
        fun draw(step: Float) {
            fun at(vararg values: Float): Float {
                val index = step.toInt().coerceAtMost(values.size - 2)
                return values[index] + (values[index + 1] - values[index]) * (step - index)
            }
            if (scan) {
                val offset = at(-0.0596f, 0f, 0.0596f, 0f, -0.0596f) * u(320)
                vertical.translationX = offset
                horizontal.translationY = offset
                val color = colors.evaluate(at(0f, 1f, 0f, 1f, 0f), light, deep) as Int
                vertical.setBackgroundColor(color)
                horizontal.setBackgroundColor(color)
            } else {
                glow.rotation = at(0f, -70f, -100f, -150f)
                dash.rotation = at(0f, -90f, -180f, -270f)
                arcs.rotation = at(0f, 45f, 135f, 225f)
            }
        }
        draw(0f)
        if (ValueAnimator.areAnimatorsEnabled()) {
            val steps = if (scan) 4 else 3
            val easing = AccelerateDecelerateInterpolator()
            palmAnimator = ValueAnimator.ofFloat(0f, steps.toFloat()).apply {
                duration = 1500L * steps
                interpolator = android.view.animation.LinearInterpolator()
                repeatCount = ValueAnimator.INFINITE
                repeatMode = if (scan) ValueAnimator.RESTART else ValueAnimator.REVERSE
                addUpdateListener {
                    val raw = it.animatedValue as Float
                    draw(raw.toInt() + easing.getInterpolation(raw % 1f))
                }
                start()
            }
        }
    }

    private fun portrait(mute: Boolean) = FrameLayout(this).apply {
        val tone = if (mute) "muted" else "dark"
        place(art("ring_arcs_$tone"), 320, 320, Gravity.CENTER)
        place(art("ring_dashed_$tone"), 291, 291, Gravity.CENTER)
        val background = FrameLayout(context).apply {
            setBackground(shape(if (mute) Color.rgb(198, 195, 208) else Color.rgb(15, 108, 19), 131))
            place(art(if (mute) "user_icon_muted" else "user_icon"), 166, 190, Gravity.CENTER)
        }
        place(background, 261, 261, Gravity.CENTER)
    }

    private fun renderIdentity() {
        val form = screen == Screen.FORM
        val done = screen == Screen.DONE
        val page = column().apply { setPadding(0, u(78), 0, u(71)) }
        val title = if (form) t("Identificação", "Identification")
            else if (done) t("Biometria registrada com sucesso!", "Biometrics registered successfully!")
            else t("Biometria validada com sucesso!", "Biometrics verified successfully!")
        val timerLabel = label("", 24, red, semibold)
        val heading = FrameLayout(this).apply {
            place(label(title, 48, green, displayFont), if (form) 480 else 640, -2, Gravity.CENTER)
            if (form) {
                val back = art("arrow_back").apply {
                    contentDescription = t("Voltar", "Back")
                    setOnClickListener { show(Screen.OPTIONS) }
                }
                place(back, 40, 42, Gravity.START or Gravity.CENTER_VERTICAL)
                place(timerLabel, 72, -2, Gravity.END or Gravity.CENTER_VERTICAL)
            }
        }
        page.add(heading, 640, 76)
        page.add(portrait(form), 320, 320, gap = if (form) 48 else 110)
        val action = button(if (form) t("Confirmar", "Confirm") else t("Finalizar", "Finish"), yellow, green) {
            if (form) operate(PalmOperation.TERMINAL, Enrollment(name.trim(), email.trim(), phone))
            else show(Screen.START)
        }
        val card = column().apply {
            background = shape(muted, 16)
            setPadding(u(32), u(32), u(32), u(32))
        }
        if (form) {
            card.add(label(t("Por favor, forneça as informações abaixo para vincular a biometria a um usuário.", "Enter the information below to link the palm scan to a user."), 24, ink).apply { gravity = Gravity.START })
            fun validate() {
                action.isEnabled = name.isNotBlank() && android.util.Patterns.EMAIL_ADDRESS.matcher(email.trim()).matches() && phone.length >= 10
                action.background = shape(if (action.isEnabled) yellow else muted, 12)
            }
            field(card, t("Nome", "Name"), t("Informe o nome completo", "Enter full name"), name, InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_CAP_WORDS, 80) { name = it; validate() }
            field(card, "Email", t("Insira o email", "Enter email"), email, InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS, 254) { email = it; validate() }
            field(card, t("Telefone", "Phone"), "+55 (DDD) 0000-0000", phone, InputType.TYPE_CLASS_NUMBER, 11) { phone = it; validate() }
            validate()
        } else {
            card.add(label(if (done) t("Novo cadastro", "New registration") else t("Identificação", "Identification"), 30, ink, displayFont).apply { gravity = Gravity.START })
            identity?.name?.takeIf { it.isNotBlank() }?.let {
                card.add(label(t("Nome", "Name"), 24, ink, semibold).apply { gravity = Gravity.START }, gap = 22)
                card.add(label(it, 26, ink).apply { gravity = Gravity.START }, gap = 4)
            }
            card.add(label("ID", 24, ink, semibold).apply { gravity = Gravity.START }, gap = 22)
            card.add(label(identity?.id ?: "—", 26, ink).apply { gravity = Gravity.START }, gap = 4)
        }
        page.add(card, 640, gap = 56)
        page.add(action, 640, 72, gap = 56)
        page.isFocusableInTouchMode = true
        val scroll = ScrollView(this).apply {
            isFillViewport = true
            addView(page, FrameLayout.LayoutParams(-1, -2))
        }
        root.place(scroll, -1, -1, Gravity.TOP)
        page.requestFocus()
        countdown { seconds ->
            if (form) timerLabel.text = "${seconds}s"
            else action.text = t("Finalizar", "Finish") + " (${seconds}s)"
        }
    }

    private fun field(page: LinearLayout, title: String, hint: String, initial: String, kind: Int, limit: Int, changed: (String) -> Unit) {
        page.add(label(title, 24, ink, semibold).apply { gravity = Gravity.START }, gap = 22)
        page.add(EditText(this).apply {
            this.hint = hint
            inputType = kind
            isSingleLine = true
            ellipsize = TextUtils.TruncateAt.END
            typeface = regular
            setTextColor(ink)
            setTextSize(TypedValue.COMPLEX_UNIT_PX, u(24).toFloat())
            background = shape(white, 6, Color.rgb(223, 226, 224))
            setPadding(u(12), 0, u(12), 0)
            filters = arrayOf(InputFilter.LengthFilter(limit))
            setText(initial)
            contentDescription = title
            addTextChangedListener(object : TextWatcher {
                override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
                override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) { changed(s.toString()) }
                override fun afterTextChanged(editable: Editable?) {}
            })
        }, height = 66, gap = 8)
    }

    private fun renderFailure() {
        val enrollment = screen == Screen.ENROLLMENT_ERROR
        val unregistered = screen == Screen.NOT_ENROLLED
        root.place(label(if (enrollment) t("Cadastro da palma", "Palm registration") else t("Leitura da palma", "Palm scan"), 48, green, displayFont), 640, -2, Gravity.TOP or Gravity.CENTER_HORIZONTAL, 78)
        val body = column().apply {
            add(art("palm_registration_failed"), 140, 140)
            add(label(if (enrollment || unregistered) t("Palma não cadastrada", "Palm not registered") else t("Não foi possível concluir", "Could not complete"), 36, ink, displayFont), gap = 32)
            add(label(when {
                enrollment -> t("Não foi possível concluir o cadastro. Entre em contato com o administrador para liberar o acesso e tente novamente.", "Registration could not be completed. Contact the administrator to enable access and try again.")
                unregistered -> t("Esta palma não está cadastrada.", "This palm is not registered.")
                else -> t("Não foi possível ler a palma. Tente novamente.", "Unable to read the palm. Please try again.")
            }, 24, ink).apply { gravity = Gravity.START }, gap = 24)
            if (!unregistered) add(label(t("Verifique a conexão do terminal antes de realizar uma nova tentativa.", "Check the terminal connection before trying again."), 24, red).apply {
                gravity = Gravity.START
                background = shape(Color.rgb(255, 248, 246), 6)
                setPadding(u(16), u(12), u(16), u(12))
            }, gap = 32)
        }
        root.place(body, 608, -2, Gravity.CENTER)
        val finish = button(t("Concluir", "Done"), yellow, green) { show(Screen.START) }
        root.place(finish, 640, 72, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL, 78)
        countdown { finish.text = t("Concluir", "Done") + " (${it}s)" }
    }

    private fun renderSettings() {
        val settings = screen == Screen.SETTINGS
        val page = column()
        val title = when (screen) {
            Screen.READ_QR -> t("Ler QR Code", "Read QR code")
            Screen.SYSTEM -> t("Informações do sistema", "System information")
            else -> t("Configurações", "Settings")
        }
        page.add(label(title, 48, green, displayFont))
        if (settings) {
            page.add(label(t("Preferências do aplicativo", "App preferences"), 30, ink), gap = 44)
            page.add(label(t("Idioma", "Language"), 28, ink, semibold), gap = 24)
            page.add(button("Português", if (english) white else green, if (english) green else white) { english = false; render() }, height = 72, gap = 24)
            page.add(button("English", if (english) green else white, if (english) white else green) { english = true; render() }, height = 72, gap = 16)
            page.add(button(t("Informações do sistema", "System information"), white, green, green) { operate(PalmOperation.MODULE_INFO) }, height = 72, gap = 32)
            page.add(button(t("Ler QR Code", "Read QR code"), white, green, green) { operate(PalmOperation.READ_QR) }, height = 72, gap = 16)
        } else {
            if (screen == Screen.SYSTEM) page.add(label("SDK Treeal · ${reader.version()}", 30, ink), gap = 40)
            when (val value = detail) {
                is ModuleInfo -> {
                    page.add(label(t("Número de série", "Serial number") + " · " + value.serial, 28, ink), gap = 24)
                    page.add(label(t("Aplicativo do módulo", "Module app") + " · " + value.app, 28, ink), gap = 24)
                    page.add(label("ROM · " + value.rom, 28, ink), gap = 24)
                }
                is QrContent -> page.add(ScrollView(this).apply {
                    addView(label(value.text, 28, ink).apply { textDirection = View.TEXT_DIRECTION_FIRST_STRONG })
                }, height = 400, gap = 32)
                else -> {
                    val prompt = if (screen == Screen.READ_QR) t("Apresente o QR Code ao leitor", "Show the QR code to the reader")
                        else t("Consultando o módulo…", "Loading module information…")
                    page.add(label(detailError ?: prompt, 28, ink), gap = 32)
                }
            }
        }
        page.add(button(t("Voltar", "Back"), white, green, green) { navigateBack() }, height = 72, gap = 32)
        root.place(page, 640, -2, Gravity.TOP or Gravity.CENTER_HORIZONTAL, 78)
    }

    private fun countdown(update: (Int) -> Unit) {
        val remaining = (deadline - android.os.SystemClock.elapsedRealtime()).coerceAtLeast(0)
        update(((remaining + 999) / 1000).toInt())
        timer = object : CountDownTimer(remaining, 250) {
            override fun onTick(millisUntilFinished: Long) = update(((millisUntilFinished + 999) / 1000).toInt())
            override fun onFinish() { identity = null; show(Screen.START) }
        }.start()
    }

    private fun operate(operation: PalmOperation, input: Enrollment? = null) {
        currentFocus?.let { view ->
            getSystemService(android.view.inputmethod.InputMethodManager::class.java).hideSoftInputFromWindow(view.windowToken, 0)
        }
        phase = "starting"
        detail = null
        detailError = null
        show(when (operation) {
            PalmOperation.READ_QR -> Screen.READ_QR
            PalmOperation.MODULE_INFO -> Screen.SYSTEM
            PalmOperation.READ -> Screen.SCAN
            PalmOperation.TERMINAL -> Screen.LOADING
            PalmOperation.QR -> Screen.QR
        })
        reader.start(operation, input, { phase = it; render() }, { result ->
            if (result is Identity) {
                identity = result
                show(if (result.enrolled) Screen.DONE else Screen.SUCCESS)
            } else {
                detail = result
                render()
            }
        }, { error ->
            if (operation == PalmOperation.READ_QR || operation == PalmOperation.MODULE_INFO) {
                detailError = t("Falha na operação", "Operation failed") + " · " + error
                render()
            } else show(when {
                operation != PalmOperation.READ -> Screen.ENROLLMENT_ERROR
                error == "NOT_ENROLLED" -> Screen.NOT_ENROLLED
                else -> Screen.ERROR
            })
        })
    }

    private fun cancel() {
        reader.cancel()
        show(Screen.START)
    }
}
