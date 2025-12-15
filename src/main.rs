use anyhow::{Context, Result};
use arboard::{Clipboard, SetExtLinux};
use reqwest::multipart::Form;
use std::{
	thread::{self, sleep},
	time::Duration,
};

#[tokio::main]
async fn main() -> Result<()> {
	let file_name = std::env::args().nth(1).context("no file name provided")?;

	let form = Form::new().file("file", file_name).await?;

	let Ok(key) = std::env::var("BANSHEESHARE2_KEY") else {
		panic!("Could not get BANSHEESHARE2_KEY environment variable");
	};

	let client = reqwest::Client::new();
	let response = client
		.post("https://bansheerubber.com/i/upload")
		.multipart(form)
		.header("Token", key)
		.send()
		.await?;

	let url = response.text().await?;

	let handle = thread::spawn(|| {
		std::fs::write(
			"/home/me/Projects/bansheeshare2/upload-debris",
			"file uploaded\n",
		)
		.expect("could not write file");

		sleep(Duration::from_secs(5));

		std::fs::write("/home/me/Projects/bansheeshare2/upload-debris", "\n")
			.expect("could not clear file");
	});

	let mut clipboard = Clipboard::new()?;
	clipboard.set().wait().text(url)?;

	handle.join().expect("could not join");

	Ok(())
}
