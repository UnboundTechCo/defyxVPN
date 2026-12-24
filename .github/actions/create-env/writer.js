const fs = require("fs");

const readJson = (path) => JSON.parse(fs.readFileSync(path, "utf8"));

const secrets = readJson(process.env.INPUT_SECRET_FILE);
const vars = readJson(process.env.INPUT_VAR_FILE);
const osName = process.env.INPUT_OS_NAME || "Linux";

const private_data =
  `
ANDROID_AD_APP_ID=${secrets.ANDROID_AD_APP_ID}
ANDROID_AD_UNIT_ID=${secrets.ANDROID_AD_UNIT_ID}
IOS_AD_APP_ID=${secrets.IOS_AD_APP_ID}
IOS_AD_UNIT_ID=${secrets.IOS_AD_UNIT_ID}

FIREBASE_PROJECT_NUMBER=${secrets.FIREBASE_PROJECT_NUMBER}
FIREBASE_PROJECT_ID=${secrets.FIREBASE_PROJECT_ID ?? ""}

FIREBASE_ANDROID_API_KEY=${secrets.FIREBASE_ANDROID_API_KEY}
FIREBASE_ANDROID_APP_ID=${secrets.FIREBASE_ANDROID_APP_ID}

FIREBASE_IOS_API_KEY=${secrets.FIREBASE_IOS_API_KEY}
FIREBASE_IOS_APP_ID=${secrets.FIREBASE_IOS_APP_ID}

FIREBASE_DESKTOP_API_KEY=${secrets.FIREBASE_DESKTOP_API_KEY ?? ""}
FIREBASE_DESKTOP_APP_ID=${secrets.FIREBASE_DESKTOP_APP_ID ?? ""}
FIREBASE_DESKTOP_MEASUREMENT_ID=${secrets.FIREBASE_DESKTOP_MEASUREMENT_ID ?? ""}
FIREBASE_DESKTOP_MP_API_SECRET=${secrets.FIREBASE_DESKTOP_MP_API_SECRET ?? ""}
`.trim() + "\n";

const private_data_windows =
  `
FIREBASE_PROJECT_ID=${secrets.FIREBASE_PROJECT_ID ?? ""}
FIREBASE_DESKTOP_API_KEY=${secrets.FIREBASE_DESKTOP_API_KEY ?? ""}
FIREBASE_DESKTOP_APP_ID=${secrets.FIREBASE_DESKTOP_APP_ID ?? ""}
FIREBASE_DESKTOP_MEASUREMENT_ID=${secrets.FIREBASE_DESKTOP_MEASUREMENT_ID ?? ""}
FIREBASE_DESKTOP_MP_API_SECRET=${secrets.FIREBASE_DESKTOP_MP_API_SECRET ?? ""}
`.trim() + "\n";

const public_data =
  `
LINK_APP_STORE=${vars.LINK_APP_STORE}
LINK_TEST_FLIGHT=${vars.LINK_TEST_FLIGHT}
LINK_GITHUB=https://github.com/${process.env.GITHUB_REPOSITORY}
LINK_GOOGLE_PLAY=${vars.LINK_GOOGLE_PLAY}
LINK_MICROSOFT_STORE=${vars.LINK_MICROSOFT_STORE ?? "https://apps.microsoft.com/detail/9n0qtbzz4kx4"}

UPDATE_FLOWLINE_PERIOD=${secrets.UPDATE_FLOWLINE_PERIOD}
WEBSITE_SIGN_UP=${secrets.WEBSITE_SIGN_UP}
WEBSITE_DONATION=${secrets.WEBSITE_DONATION}
API_BASE_URL=${secrets.API_BASE_URL}
YOUTUBE_CHANNEL=${secrets.YOUTUBE_CHANNEL}
`.trim() + "\n";

const data =
  osName === "windows"
    ? public_data + private_data_windows
    : public_data + private_data;

fs.writeFileSync(".env", data);

console.log("Generated .env file");
