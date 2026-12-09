package com.sigma.blackink;

import android.app.Activity;
import android.app.AlertDialog;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.BitmapFactory;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.view.animation.AlphaAnimation;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import android.content.SharedPreferences;

public class MainActivity extends Activity {
    private static final String PREFS = "black_ink_save";
    private static final String KEY_LAST_NAME = "last_name";
    private static final String KEY_LAST_STORY = "last_story";
    private static final int BG = Color.rgb(9, 9, 11);
    private static final int PANEL = Color.rgb(24, 22, 23);
    private static final int RED = Color.rgb(157, 35, 42);
    private static final int CREAM = Color.rgb(226, 214, 190);
    private LinearLayout root;
    private SharedPreferences save;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        save = getSharedPreferences(PREFS, MODE_PRIVATE);
        getWindow().setStatusBarColor(BG);
        getWindow().setNavigationBarColor(BG);
        getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE);
        showLoading();
    }

    private GradientDrawable shape(int color, int radius, int strokeColor, int strokeWidth) {
        GradientDrawable d = new GradientDrawable();
        d.setColor(color);
        d.setCornerRadius(dp(radius));
        if (strokeWidth > 0) d.setStroke(dp(strokeWidth), strokeColor);
        return d;
    }

    private int dp(float value) {
        return (int) (value * getResources().getDisplayMetrics().density + 0.5f);
    }

    private TextView text(String value, int size, int color, boolean bold) {
        TextView t = new TextView(this);
        t.setText(value);
        t.setTextSize(size);
        t.setTextColor(color);
        t.setGravity(Gravity.CENTER);
        if (bold) t.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        return t;
    }

    private LinearLayout column() {
        LinearLayout l = new LinearLayout(this);
        l.setOrientation(LinearLayout.VERTICAL);
        l.setGravity(Gravity.CENTER_HORIZONTAL);
        return l;
    }

    private void baseScreen() {
        root = column();
        root.setPadding(dp(22), dp(20), dp(22), dp(20));
        root.setBackground(new GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                new int[]{Color.rgb(24, 16, 18), BG, Color.rgb(12, 10, 12)}));
        setContentView(root);
    }

    private void showLoading() {
        baseScreen();
        root.setGravity(Gravity.CENTER);
        ImageView splash = new ImageView(this);
        try {
            splash.setImageBitmap(BitmapFactory.decodeStream(getAssets().open("loading_screen.png")));
            splash.setScaleType(ImageView.ScaleType.CENTER_CROP);
        } catch (Exception ignored) {
            splash.setImageResource(android.R.drawable.ic_menu_gallery);
            splash.setBackgroundColor(BG);
        }
        root.addView(splash, new LinearLayout.LayoutParams(-1, 0, 1f));
        TextView loading = text("BLACK INK  •  LOADING", 12, CREAM, true);
        loading.setLetterSpacing(0.18f);
        root.addView(loading, new LinearLayout.LayoutParams(-1, dp(54)));
        AlphaAnimation fade = new AlphaAnimation(0.25f, 1f);
        fade.setDuration(1100);
        fade.setRepeatCount(1);
        fade.setRepeatMode(AlphaAnimation.REVERSE);
        splash.startAnimation(fade);
        root.postDelayed(this::showMenu, 2200);
    }

    private void addGap(LinearLayout parent, int height) {
        View v = new View(this);
        parent.addView(v, new LinearLayout.LayoutParams(1, dp(height)));
    }

    private Button makeButton(String label, boolean primary) {
        Button b = new Button(this);
        b.setText(label);
        b.setAllCaps(false);
        b.setTextSize(15);
        b.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        b.setTextColor(primary ? Color.WHITE : CREAM);
        b.setBackground(shape(primary ? RED : PANEL, 16,
                primary ? RED : Color.rgb(75, 62, 59), 1));
        b.setPadding(dp(14), dp(8), dp(14), dp(8));
        return b;
    }

    private void showMenu() {
        baseScreen();
        root.setGravity(Gravity.CENTER);
        TextView eyebrow = text("A DARK INTERACTIVE STORY", 10, Color.rgb(170, 130, 125), true);
        eyebrow.setLetterSpacing(0.22f);
        root.addView(eyebrow);
        addGap(root, 10);
        TextView title = text("BLACK INK", 38, CREAM, true);
        title.setLetterSpacing(0.12f);
        root.addView(title);
        root.addView(text("Каждая страница хранит свою историю.", 14,
                Color.rgb(166, 155, 145), false));
        addGap(root, 38);

        Button fresh = makeButton("Новая история", true);
        root.addView(fresh, new LinearLayout.LayoutParams(-1, dp(58)));
        fresh.setOnClickListener(v -> showNotebook(false));
        addGap(root, 12);

        Button resume = makeButton("Продолжить", false);
        root.addView(resume, new LinearLayout.LayoutParams(-1, dp(54)));
        resume.setOnClickListener(v -> {
            if (save.getString(KEY_LAST_NAME, "").isEmpty()) {
                Toast.makeText(this, "Сначала начни новую историю.", Toast.LENGTH_SHORT).show();
            } else showNotebook(true);
        });
        addGap(root, 12);

        Button settings = makeButton("Настройки", false);
        root.addView(settings, new LinearLayout.LayoutParams(-1, dp(54)));
        settings.setOnClickListener(v -> showSettings());
        addGap(root, 34);
        root.addView(text("FICTIONAL GAME  •  VERSION 1.0", 10,
                Color.rgb(105, 96, 91), false));
    }

    private void showSettings() {
        new AlertDialog.Builder(this)
                .setTitle("Настройки")
                .setMessage("BLACK INK — атмосферная вымышленная игра.\n\nЗвук и дополнительные эффекты появятся в следующих обновлениях.")
                .setPositiveButton("Понятно", (d, w) -> d.dismiss())
                .show();
    }

    private void showNotebook(boolean restore) {
        baseScreen();
        root.setGravity(Gravity.TOP);
        TextView back = text("‹   В ГЛАВНОЕ МЕНЮ", 12, CREAM, true);
        back.setGravity(Gravity.START | Gravity.CENTER_VERTICAL);
        root.addView(back, new LinearLayout.LayoutParams(-1, dp(42)));
        back.setOnClickListener(v -> showMenu());

        addGap(root, 10);
        TextView heading = text("ЧЁРНАЯ ТЕТРАДЬ", 25, CREAM, true);
        heading.setLetterSpacing(0.08f);
        root.addView(heading);
        root.addView(text("Страница I  •  Запись", 11, Color.rgb(165, 133, 119), false));
        addGap(root, 22);

        LinearLayout page = column();
        page.setGravity(Gravity.TOP | Gravity.CENTER_HORIZONTAL);
        page.setPadding(dp(18), dp(22), dp(18), dp(22));
        page.setBackground(shape(Color.rgb(42, 34, 30), 18, Color.rgb(105, 79, 62), 1));
        root.addView(page, new LinearLayout.LayoutParams(-1, 0, 1f));

        TextView pageTitle = text("ИМЯ В ТЕТРАДИ", 12, Color.rgb(190, 151, 126), true);
        pageTitle.setLetterSpacing(0.16f);
        page.addView(pageTitle);
        addGap(page, 16);

        EditText name = new EditText(this);
        name.setSingleLine(true);
        name.setTextSize(20);
        name.setTextColor(CREAM);
        name.setHintTextColor(Color.rgb(137, 122, 111));
        name.setHint("Введи имя персонажа...");
        name.setGravity(Gravity.CENTER);
        name.setPadding(dp(8), dp(12), dp(8), dp(12));
        name.setBackground(shape(Color.rgb(31, 26, 24), 10, Color.rgb(103, 75, 61), 1));
        if (restore) name.setText(save.getString(KEY_LAST_NAME, ""));
        page.addView(name, new LinearLayout.LayoutParams(-1, dp(58)));

        addGap(page, 18);
        page.addView(text("Чернила впитываются в бумагу.\nИстория начинается с одного имени.", 13,
                Color.rgb(177, 160, 143), false));
        addGap(page, 22);

        Button write = makeButton("ОСТАВИТЬ ЗАПИСЬ", true);
        page.addView(write, new LinearLayout.LayoutParams(-1, dp(54)));
        TextView result = text("", 14, CREAM, false);
        result.setPadding(dp(8), dp(20), dp(8), dp(8));
        page.addView(result);
        String oldStory = save.getString(KEY_LAST_STORY, "");
        if (restore && !oldStory.isEmpty()) result.setText(oldStory);

        write.setOnClickListener(v -> {
            String entered = name.getText().toString().trim();
            if (entered.length() < 2) {
                name.setError("Введи имя хотя бы из двух символов");
                return;
            }
            String story = "Страница дрогнула, а чернила медленно проявили новую строку...\n\n"
                    + "«" + entered + "» — имя героя этой вымышленной истории. "
                    + "Продолжение скрыто на следующей странице.";
            save.edit().putString(KEY_LAST_NAME, entered)
                    .putString(KEY_LAST_STORY, story).apply();
            result.setText(story);
            Toast.makeText(this, "Запись сохранена", Toast.LENGTH_SHORT).show();
        });

        addGap(root, 14);
        root.addView(text("BLACK INK  •  НЕ ЗАКРЫВАЙ ТЕТРАДЬ", 9,
                Color.rgb(104, 93, 88), true));
    }
}
