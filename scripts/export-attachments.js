// Load the SDK and any functions needed for JavaScript
import { S3Client, 
    ListObjectsV2Command, 
    GetObjectCommand
} from '@aws-sdk/client-s3';
import promptSync from 'prompt-sync';
import { fileURLToPath } from "url";
import { Command, Option } from "commander";
import path from "path";
import { exit } from 'process';
import fs from 'fs/promises';

const program = new Command()
program
  .version('1.0.0', '-v, --version')
  .usage('[OPTIONS]...')
  .addOption(new Option('-e, --env <value>', 'environment (dev/stage/prod)').choices(['dev', 'stage', 'prod']))
  .addOption(new Option('-p, --product <value>', 'product (100/300)').choices(['100', '300']))
  .option('-i, --company-id <value>', 'account company id')
  .option('-s, --start-date <date>', '(optional) start date in the form YYYY-MM-DD')
  .option('-f, --finish-date <date>', '(optional) finish date in the form YYYY-MM-DD')
  .option('-o, --output-file <file>', 'zip file output name')
  .addOption(new Option('-l, --level <value>', 'group by level (0/1/2)').choices(['0', '1', '2']))
  .option('-f, --filter <pattern>', "(optional) filter to export files by certain criteria (e.g., *.pdf)")
  .option('-a, --askOptional', 'when the script is run, ask for input of optional parameters (filter and start & finish dates)')
  .parse(process.argv)
  .showHelpAfterError();

var config = program.opts()
config.base_dir = `${process.env.HOME}/__s3DownloadsFolder__`
const prompt = promptSync();
const TERMINAL_WIDTH = 80;
const s3 = new S3Client({ region: "us-east-1" });


function logMessageWithStars(message) {
    process.stdout.write("\n");
    logStars(TERMINAL_WIDTH);
    let left_stars = Math.floor((TERMINAL_WIDTH - message.length - 2) / 2);
    let right_stars = Math.floor((TERMINAL_WIDTH - message.length)) % 2 == 1 ? left_stars + 1 : left_stars;
    logStars(left_stars, false);
    process.stdout.write(" " + message + " ");
    logStars(right_stars);
    logStars(TERMINAL_WIDTH);
    process.stdout.write("\n");
}

function logStars(numStars, newLine = true) {
    for (var i = 0; i < numStars; i++) {
        process.stdout.write("*");
    }
    if (newLine) {
        process.stdout.write("\n")
    }
}

function repeatedlyPrompt(promptMessage, keyName, validResponses) {
    config[keyName] = prompt(promptMessage + " (" + validResponses.join("/") + "): ").toLowerCase();
    while (!validResponses.includes(config[keyName])) {
        config[keyName] = prompt("Invalid " + keyName + ", please enter one of " + validResponses.join("/") + ": ").toLowerCase();
    }
}

function optionallyPrompt(promptMessage, keyName) {
    var decision = prompt(`Would you like to enter a ${keyName.replaceAll("D", " d")} [y/n]: `).toLowerCase();
    while (decision != 'y' && decision != "n") {
        console.log(`Error: Received '${decision}' but expected [y/n]`);
        decision = prompt(`Would you like to enter a ${keyName.replaceAll("D", " d")} [y/n]: `);
    }
    if (decision == "y") {
        config[keyName] = prompt(promptMessage + ": ");
    } else {
        config[keyName] = null;
    }

}

function readInput() {
    if (config.env == null) {
        repeatedlyPrompt("Please enter the environment", "env", ["dev", "stage", "prod"]);
    }
    if (config.product == null) {
        repeatedlyPrompt("Please enter the product", "product", ["100", "300"]);
    }
    if (config.companyId == null) {
        config['companyId'] = prompt("Please enter the account company id: ");
    }
    if (config.outputFile == null) {
        config['outputFile'] = prompt("Please enter the zip file output name: ")
    }
    if (config.level == null) {
        repeatedlyPrompt("Please enter the level you want to group by. Possible levels include:\n\
    0 - All attachments are in the same directory\n    1 - Attachments are grouped in subdirectories by month\n\
    2 - Attachments are grouped in subdirectories by month, and then further grouped in subdirectories by day",
        "level", ["0", "1", "2"]);
    }
    if (config.askOptional) {
        if (config.startDate == null) {
            optionallyPrompt("Please enter the start date in the form YYYY-MM-DD", "startDate");
        } 
        if (config.finishDate == null) {
            optionallyPrompt("Please enter the finish date in the form YYYY-MM-DD", "finishDate");
        }
        if (config.filter == null) {
            optionallyPrompt("Please enter a filter to only export files by a certain criteria (e.g., *.jpg, *.pdf, WorkOrder*)", "filter")
        }
    }
}

// Depending on the environment and product, assign the bucket to search in
function determineBucket() {
    if (config.env == "prod" && config.product == "300") {
        config['bucket'] = 'techtool';
    } else if (config.env == "prod" && config.product == "100") {
        config['bucket'] = 'techtoolsmb';
    } else if (config.env == "stage" && config.product == "300") {
        config['bucket'] = 'techtoolstage';
    } else if (config.env == "stage" && config.product == "100") {
        config['bucket'] = 'techtoolsmbstage';
    } else {
        config['bucket'] = 'ifs-dev-techtool';
    }
}

function determineRootDir() {
    if (config.product == "300") {
        config['rootDir'] = 'account_data';
    } else {
        config['rootDir'] = 'smb_account_data';
    }
}

function parseStartDateInfo() {
    if (config.startDate != null) {
        config.startYear = config.startDate.getFullYear();
        config.startMonth = (config.startDate.getMonth() + 1).toString().padStart(2, '0');
        config.startDay = (config.startDate.getDate()).toString().padStart(2, '0');
    }
}

function convertDateStringsToDates() {
    if (config.startDate != null) {
        config.startDate = new Date(config.startDate.replaceAll("-", '/'));
    }
    if (config.finishDate != null) {
        config.finishDate = new Date(config.finishDate.replaceAll("-", '/'));
    }
}

async function main() {
    logMessageWithStars(`Welcome to the attachment export script`);
    readInput();
    convertDateStringsToDates();
    determineBucket();
    determineRootDir();
    await findFirstFile();
    try {
        await fs.mkdir(config.base_dir);
    } catch (err) {
        if (err.code !== 'EEXIST') {
            throw err;
        }
    }
    downloadAttachments();
}

async function findFirstFile() {
    parseStartDateInfo();
    var response = null;
    while (response == null || response.KeyCount == 0) {
        // If we've queried before to no avail, try the next day
        if (response != null) {
            config.startDate.setDate(config.startDate.getDate() + 1);
            parseStartDateInfo();
        }
        const listInput = {
            Bucket: config.bucket,
            EncodingType: "url",
            MaxKeys: 1,
            Prefix: `${config.rootDir}/${config.companyId}/content/${config.startYear}/${config.startMonth}/${config.startDay}`
        };
        console.log("Prefix is: \n" + listInput.Prefix);
        const command = new ListObjectsV2Command(listInput);
        response = await s3.send(command);
        console.log("Response is: \n" + JSON.stringify(response, null, 2));
    }
    config.firstFile = response.Contents[0].Key;
    config.continuationToken = response.NextContinuationToken
}

async function downloadObjectForKey(key) {
    console.log(`Downloading object with key: ${key}`);
    const getObjectInput = { 
        Bucket: config.bucket, 
        Key: key
    };
    const command = new GetObjectCommand(getObjectInput);
    const response = await s3.send(command);
    switch(config.level) {
        case "0": 
            var filename = path.basename(key);
            console.log(`Downloaded file: ${filename}`);
            const fileContent = await response.Body.transformToByteArray();
            const buffer = Buffer.from(fileContent)
            try {
                await fs.writeFile(`${config.base_dir}/${filename}`, buffer)
            } catch(err) {
                console.log("Error writing to file with name: " + filename);
                console.log("Error is: " + err);
            }
            break;
    }
    console.log(`End of downloading object with key: ${key.replaceAll("+", " ")}`);
}

async function downloadAttachments() {
    await downloadObjectForKey(decodeURI(config.firstFile.replaceAll("+", " ")));
    var reachedFinishDate = false;
    while (config.continuationToken != null && !reachedFinishDate) {
        const listInput = {
            Bucket: config.bucket, // required
            EncodingType: "url",
            MaxKeys: 1000,
            continuationToken: config.continuationToken,
            StartAfter: config.firstFile
        };
        const listObjectsCommand = new ListObjectsV2Command(listInput);
        const listObjectsResponse = await s3.send(listObjectsCommand);
        config.continuationToken = listObjectsResponse.NextContinuationToken;
        console.log("Received: " + listObjectsResponse.KeyCount + " filenames");
        for (var i = 0; i < listObjectsResponse.KeyCount; i++) {
            const key = listObjectsResponse.Contents[i].Key
            if (!key.includes("cache/r_w100") && !key.includes("cache/r_w1024")) {
                await downloadObjectForKey(decodeURI(key.replaceAll("+", " ")));
            }
        }
        exit();
    }
}

// var input = { // ListObjectsV2Request
//   Bucket: config.bucket, // required
//   EncodingType: "url",
//   Prefix: `${config.rootDir}/${config.companyId}/content/`,
//   StartAfter: `${config}`
//   ContinuationToken: null,
// };
// const command = new ListObjectsV2Command(input);
// const response = await client.send(command);
// { // ListObjectsV2Output
//   IsTruncated: true || false,
//   Contents: [ // ObjectList
//     { // Object
//       Key: "STRING_VALUE",
//       LastModified: new Date("TIMESTAMP"),
//       ETag: "STRING_VALUE",
//       ChecksumAlgorithm: [ // ChecksumAlgorithmList
//         "CRC32" || "CRC32C" || "SHA1" || "SHA256",
//       ],
//       Size: Number("long"),
//       StorageClass: "STANDARD" || "REDUCED_REDUNDANCY" || "GLACIER" || "STANDARD_IA" || "ONEZONE_IA" || "INTELLIGENT_TIERING" || "DEEP_ARCHIVE" || "OUTPOSTS" || "GLACIER_IR" || "SNOW",
//       Owner: { // Owner
//         DisplayName: "STRING_VALUE",
//         ID: "STRING_VALUE",
//       },
//       RestoreStatus: { // RestoreStatus
//         IsRestoreInProgress: true || false,
//         RestoreExpiryDate: new Date("TIMESTAMP"),
//       },
//     },
//   ],
//   Name: "STRING_VALUE",
//   Prefix: "STRING_VALUE",
//   Delimiter: "STRING_VALUE",
//   MaxKeys: Number("int"),
//   CommonPrefixes: [ // CommonPrefixList
//     { // CommonPrefix
//       Prefix: "STRING_VALUE",
//     },
//   ],
//   EncodingType: "url",
//   KeyCount: Number("int"),
//   ContinuationToken: "STRING_VALUE",
//   NextContinuationToken: "STRING_VALUE",
//   StartAfter: "STRING_VALUE",
//   RequestCharged: "requester",
// };



// Equivalent to if __name__ == "__main__" in js es6
if (process.argv[1] === fileURLToPath(import.meta.url)) {
    main()
}