<h1 align="center" id="title">Manga Tracker</h1>  
  
<p id="description">A personal progressive web application (PWA) designed to track, manage, and update your manga, manhwa, and manhua reading progress in real-time, synchronized with Supabase.</p>  
</br>  
<h2>🧐 Features</h2>

- **Tab Navigation**: Organize your library into 'Reading', 'Up to Date', 'Completed', and 'Account' sections.
- **Smart Filtering**: Automatic transition between lists based on your reading progress and completion status.
- **Custom Library & Cover Upload**: Manually add and edit titles, types (Manga, Manhwa, Manhua), publication status, and custom covers (automatically compressed and hosted via Supabase Storage).
- **Progress & Quick Controls**: Increment/decrement chapters with one tap or edit details directly through the edit modal.
- **Reading Statistics**: View library counts, total chapters read, and estimated reading time in your profile tab.
- **Swipe to Delete**: Delete any title from any list with a simple swipe gesture and confirmation prompt.
- **Reading URL**: Save and launch the external link of where you read each title.
- **Email Caching**: Pre-fills the login screen with your last authenticated email.
- **Dark Theme**: Modern layout featuring a dark background with custom yellow accents.

</br>  
  
<h2>💻 Built with</h2>  

- Flutter SDK (Dart)
- Supabase (Database, Authentication & Storage)
- Netlify Hosting
  
</br>  
  
<h2>🚀 Mandatory Technologies to run</h2>  

- [Flutter SDK](https://docs.flutter.dev/get-started/install)  
- [Google Chrome](https://www.google.com/chrome/)  
  
</br>  
  
<h2>🛠️ How to use:</h2>  

- In the root of your project, create an `env.json` file:

```json
{
  "SUPABASE_URL": "[https://your-project.supabase.co](https://your-project.supabase.co)",
  "SUPABASE_PUBLI_KEY": "sb_publishable_your_key"
}
```
In the terminal:
```
# Clone the project
git clone [https://github.com/SEU_USUARIO/manga-tracker.git](https://github.com/SEU_USUARIO/manga-tracker.git)  

# Go to the project folder  
cd manga-tracker

# Run the application
flutter run -d chrome --dart-define-from-file=env.json
```
Or you can press F5 using VS Code with launch.json configured.
