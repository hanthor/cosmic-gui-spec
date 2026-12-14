use cosmic::cosmic_config::{self, CosmicConfigEntry};
use cosmic::widget;

const APP_ID: &str = "io.github.example.GoodApp";

fn main() -> cosmic::iced::Result {
    let settings = cosmic::app::Settings::default()
        .size_limits(cosmic::iced::Limits::NONE.min_width(360.0).min_height(180.0));
    cosmic::app::run::<App>(settings, ())
}

fn view() {
    let space_s = cosmic::theme::spacing().space_s;
    let _ = widget::column::with_capacity(1)
        .spacing(space_s)
        .push(widget::text::title3(fl!("welcome")));
    let _ = widget::button::suggested(fl!("ok"));
}
