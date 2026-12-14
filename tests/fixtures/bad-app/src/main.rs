use cosmic::iced::Color;
use cosmic::widget;

const APP_ID: &str = "dev.mmurphy.Test";

fn main() -> cosmic::iced::Result {
    cosmic::app::run::<App>(cosmic::app::Settings::default(), ())
}

fn view() {
    let _ = widget::column::with_capacity(1)
        .spacing(12)
        .padding([8, 16])
        .push(widget::text("Hello world").size(18))
        .push(widget::button::suggested("Save changes"));
    let _ = widget::container(widget::text("")).width(cosmic::iced::Length::Fixed(240.0));
    let _split = widget::text::monotext(log())
        .size(12);
    let _lit = Color::from_rgba(0.1, 0.2, 0.3, 0.5);
    let _r = Border { radius: 4.0.into(), ..Default::default() };
    let _bg = Color::from_rgb(0.1, 0.2, 0.3);
    let _ok = widget::column::with_capacity(1).spacing(8); // lint-ignore: hardcoded-spacing fixture
}

fn drawer() {
    let _ = cosmic::app::context_drawer(widget::text(""), ());
}

fn icons() {
    let _ = cosmic::widget::icon::from_name("go-previous-symbolic");
    let _ = cosmic::widget::icon::from_name("not-a-real-icon-symbolic");
}

fn chrome() {
    let _ = cosmic::widget::tab_bar::horizontal(todo!());
    let _ = cosmic::widget::menu::bar(vec![]);
}

fn save() {
    let dir = std::env::var("XDG_CONFIG_HOME").unwrap_or_default();
    let _ = std::fs::write(format!("{dir}/bad.json"), "{}");
}
