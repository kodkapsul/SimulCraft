//! JSON translation catalogs loaded by the Rust desktop interface.

use std::collections::HashMap;
use std::sync::{Mutex, OnceLock};

const CATALOGS: &[(&str, &str)] = &[
    ("en", include_str!("../../../assets/locales/en.json")),
    ("tr", include_str!("../../../assets/locales/tr.json")),
];

struct Catalog {
    locale: String,
    map: HashMap<String, String>,
}

impl Catalog {
    fn load(locale: &str) -> Self {
        let src = CATALOGS
            .iter()
            .find(|(c, _)| *c == locale)
            .map(|(_, s)| *s)
            .unwrap_or("");
        Self {
            locale: locale.into(),
            map: parse_catalog(src),
        }
    }
}

fn state() -> &'static Mutex<Catalog> {
    static STATE: OnceLock<Mutex<Catalog>> = OnceLock::new();
    STATE.get_or_init(|| Mutex::new(Catalog::load("en")))
}

pub fn set_locale(locale: &str) {
    let loc = if CATALOGS.iter().any(|(c, _)| *c == locale) {
        locale
    } else {
        "en"
    };
    let mut g = state().lock().expect("i18n lock");
    if g.locale == loc {
        return;
    }
    *g = Catalog::load(loc);
}

pub fn locale() -> String {
    state().lock().expect("i18n lock").locale.clone()
}

/// Look up a source string. Missing entries return the source unchanged.
pub fn tr(source: &str) -> String {
    let g = state().lock().expect("i18n lock");
    g.map
        .get(source)
        .cloned()
        .unwrap_or_else(|| source.to_string())
}

/// No-op macro that marks a static string literal for translation extraction tooling.
/// Expands directly to the expression at compile time.
#[macro_export]
macro_rules! tr_noop {
    ($s:expr) => {
        $s
    };
}

fn parse_catalog(src: &str) -> HashMap<String, String> {
    let mut catalog: HashMap<String, String> =
        serde_json::from_str(src).expect("embedded locale catalog must be valid JSON");
    catalog.retain(|_, translation| !translation.is_empty());
    catalog
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::Mutex;

    static TEST_LOCK: Mutex<()> = Mutex::new(());

    #[test]
    fn turkish_file_menu() {
        let _guard = TEST_LOCK.lock().unwrap();
        set_locale("tr");
        assert_eq!(tr("&File"), "&Dosya");
        assert_ne!(tr("Settings"), "Settings");
        assert_eq!(tr("this is not a key"), "this is not a key");
        set_locale("en");
        // English catalog is identity or close; missing still returns source.
        let s = tr("&File");
        assert!(s.contains("File"), "{s}");
    }

    #[test]
    fn turkish_status_messages() {
        let _guard = TEST_LOCK.lock().unwrap();
        set_locale("tr");
        assert_eq!(tr("Running"), "Çalışıyor");
        assert_eq!(tr("Paused"), "Duraklatıldı");
        assert_eq!(tr("Stopped"), "Durduruldu");
        assert_eq!(
            tr("NonLinear Not Converging"),
            "Doğrusal Olmayan Yakınsamıyor"
        );
        set_locale("en");
        assert_eq!(tr("Running"), "Running");
        assert_eq!(tr("NonLinear Not Converging"), "NonLinear Not Converging");
    }

    #[test]
    fn turkish_current_flow_animation_speed() {
        let _guard = TEST_LOCK.lock().unwrap();
        set_locale("tr");
        assert_eq!(
            tr("Current Flow Animation Speed"),
            "Akım Akışı Animasyon Hızı"
        );
        assert_eq!(tr("Default"), "Varsayılan");
        set_locale("en");
        assert_eq!(
            tr("Current Flow Animation Speed"),
            "Current Flow Animation Speed"
        );
        assert_eq!(tr("Default"), "Default");
    }

    #[test]
    fn json_catalog_decodes_escaped_strings() {
        let map = parse_catalog(r#"{"&File":"&Dosya","A\nB":"Satır","Missing":""}"#);
        assert_eq!(map["&File"], "&Dosya");
        assert_eq!(map["A\nB"], "Satır");
        assert!(!map.contains_key("Missing"));
    }
}
