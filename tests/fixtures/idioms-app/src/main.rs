// An app with its own tr() catalogue (no i18n.toml, no settings to store) and the documented
// layout idioms. The lint must report nothing here.
use cosmic::iced::{Border, Color, Length};
use cosmic::widget;

const APP_ID: &str = "io.github.example.IdiomsApp";

fn tr(key: &str) -> String { key.to_string() }

fn main() -> cosmic::iced::Result {
    let settings = cosmic::app::Settings::default()
        .size_limits(cosmic::iced::Limits::NONE.min_width(360.0).min_height(180.0));
    cosmic::app::run::<App>(settings, ())
}

fn view(accent: Color) {
    // spacer, hairline rule and icon box
    let _ = widget::container(widget::space::horizontal().width(Length::Fixed(20.0)))
        .height(Length::Fixed(1.0));
    let _ = widget::container(widget::space::horizontal().width(Length::Fixed(8.0)))
        .height(Length::Fixed(8.0))
        .class(widget::container::Style {
            border: Border { radius: 4.0.into(), ..Default::default() }, // circle
            ..Default::default()
        });
    let _ = widget::container(widget::icon::from_name("go-previous-symbolic").size(48).icon())
        .width(Length::Fixed(96.0))
        .height(Length::Fixed(96.0));
    // colour from the theme with only a literal alpha
    let _tint = Color::from_rgba(accent.r, accent.g, accent.b, 0.18);
    let _ = widget::text::monotext(tr("hello"));
    let _ = widget::text::title3(tr("hello"));
}

/// Docs may quote "Hello world" freely.
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn literals_in_tests_are_fine() {
        let _ = widget::text("Hello world").size(18);
        assert_eq!(tr("x"), "x");
        let _ = widget::container(widget::text("")).width(Length::Fixed(240.0));
    }
}
