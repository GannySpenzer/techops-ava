#!/usr/bin/env node
// Load the SDK and any functions needed for JavaScript
import { S3Client, ListObjectsV2Command, GetObjectCommand} from '@aws-sdk/client-s3';
import promptSync from 'prompt-sync';
import { fileURLToPath } from "url";
import { Command, Option } from "commander";
import path from "path";
import { exit } from 'process';
import fs from 'fs/promises';
import fse from 'fs-extra/esm'
import { zip } from 'zip-a-folder';

export const DATE_OFFSET_INDEX = 4;
export const MONTH_OFFSET_INDEX = 5;
export const YEAR_OFFSET_INDEX = 6;

process.on("SIGINT", async () => {
    console.log("\nDetected SIGINT signal. Cleaning up downloaded files before exiting.");
    try {
        await cleanUpFiles();
    } catch(err) {
        console.log("Error while cleaning up downloaded files.");
        throw err;
    }
    console.log("Successfully cleaned up downloaded files. Exiting now.");
    exit();
})

class FileToDownload {
    constructor(filepath, regex) {
        this.filepath = decodeURIComponent(filepath.replaceAll("+", " "));
        this.filepathArr = this.filepath.split(`${path.posix.sep}`);
        this.date = this.filepathArr[this.filepathArr.length - DATE_OFFSET_INDEX];
        this.month = this.filepathArr[this.filepathArr.length - MONTH_OFFSET_INDEX];
        this.year = this.filepathArr[this.filepathArr.length - YEAR_OFFSET_INDEX];
        this.dateObj = new Date(`${this.month}/${this.date}/${this.year}`);
        this.isValidDate = this.dateObj.toString() != "Invalid Date";
        this.regex = new RegExp(regex);
    }

    isWithinDates(startDate, finishDate) {
        return this.isValidDate && (((startDate.getFullYear() < this.dateObj.getFullYear()) ||  

        (startDate.getFullYear() == this.dateObj.getFullYear() && 
        startDate.getMonth() < this.dateObj.getMonth()) ||

        (startDate.getFullYear() == this.dateObj.getFullYear() && 
        startDate.getMonth() == this.dateObj.getMonth() &&
        startDate.getDate() <= this.dateObj.getDate())) &&
        
        ((this.dateObj.getFullYear() < finishDate.getFullYear()) ||  
        
        (this.dateObj.getFullYear() == finishDate.getFullYear() && 
        this.dateObj.getMonth() < finishDate.getMonth()) ||

        (this.dateObj.getFullYear() == finishDate.getFullYear() && 
        this.dateObj.getMonth() == finishDate.getMonth() &&
        this.dateObj.getDate() <= finishDate.getDate())));
        
    }

    // Checks to see if this file is a cache file
    isCacheFile() {
        return path.basename(path.dirname(this.filepath)) === "cache" || 
               path.basename(this.filepath).startsWith("r_w1024") || 
               path.basename(this.filepath).startsWith("r_w100");
    }

    fitsRegex() {
        return this.regex.test(this.filepath);
    }

    shouldBeDownloaded(startDate, finishDate) {
        return !this.isCacheFile() && this.isWithinDates(startDate, finishDate) && this.fitsRegex();
    }
    
    getFilename(level, isMultipleYears) {
        var filename = "";
        if (level != "0" && isMultipleYears) {
            filename += path.join(`${this.year}`);
        }
        switch(level) {
            case "0":
                filename = path.basename(this.filepath);
                break;
            case "1":
                filename = path.join(filename, `${this.month}`, `${path.basename(this.filepath)}`);
                break;
            case "2":
                filename = path.join(filename, `${this.month}`, `${this.date}`, `${path.basename(this.filepath)}`);
                break;
        }
        return filename;
    }
}

const program = new Command();
program
  .version('1.0.0', '-v, --version')
  .usage('[OPTIONS]...')
  .addOption(new Option('-e, --env <value>', 'environment').choices(['dev', 'stage', 'prod']))
  .addOption(new Option('-p, --product <value>', 'product').choices(['100', '300']))
  .option('-i, --company-id <value>', 'account company id')
  .option('-o, --output-file <file>', 'zip file output name')
  .addOption(new Option('-l, --level <value>', 'group by level - higher number is more subdirectories').choices(['0', '1', '2']))
  .option('-s, --start-date <date>', '(optional) start date in the form MM-DD-YYYY')
  .option('-f, --finish-date <date>', '(optional) finish date in the form MM-DD-YYYY')
  .option('-r, --regex <pattern>', "(optional) regex to export files by certain criteria (e.g., \".*.pdf\")")
  .addOption(new Option('-b, --verbose <level>', '(optional) level of verbosity in log messages (0 is most verbose, 5 is least)').default('2').choices(['0', '1', '2', '3', '4', '5']))
  .option('-a, --askOptional', 'when the script is run, ask for input of optional parameters (start & finish dates, regex, and verbose)')
  .parse(process.argv)
  .showHelpAfterError();
var config = program.opts();
const prompt = promptSync();
const TERMINAL_WIDTH = 80;
const s3 = new S3Client({ region: "us-east-1" });


async function main() {
    logMessageWithStars(`Welcome to the attachment export script`);
    readInput();
    convertDateStringsToDates();
    determineBucket();
    determineRootAWSDir();
    const firstFile = await findFirstFile();
    await makeInitialDirectory();
    await downloadAttachments(firstFile);
    await zipAttachments();
    await cleanUpFiles();
    logMessageWithStars(`Finished Zipping. Zip is named: ${path.join(`${process.env.HOME}`, `${config.outputFile}`)}`);
    console.log("Note: All files downloaded (not inside of the zip) have been deleted.");
}
  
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
        process.stdout.write("\n");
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
        config['outputFile'] = prompt("Please enter the zip file output name: ");
    }
    if (config.level == null) {
        repeatedlyPrompt("Please enter the level you want to group by. Possible levels include:\n\
    0 - All attachments are in the same directory\n    1 - Attachments are grouped in subdirectories by month\n\
    2 - Attachments are grouped in subdirectories by month, and then further grouped in subdirectories by day",
        "level", ["0", "1", "2"]);
    }
    if (config.askOptional) {
        if (config.startDate == null) {
            optionallyPrompt("Please enter the start date in the form MM-DD-YYYY", "startDate");
        } 
        if (config.finishDate == null) {
            optionallyPrompt("Please enter the finish date in the form MM-DD-YYYY", "finishDate");
        }
        if (config.regex == null) {
            optionallyPrompt("Please enter a regex to only export files by a certain criteria (e.g., \".*.pdf\")", "regex");
        }
    }
    if (config.regex == null) {
        config.regex = "";
    }
    config.isMultipleYears = false;
    config.verbose = Number(config.verbose);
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

function convertDateStringsToDates() {
    if (config.startDate != null) {
        config.startDate = new Date(config.startDate.replaceAll("-", '/'));
    } else {
        config.startDate = new Date("01/01/2008");
        console.log("No start date given. Defaulting to: " + config.startDate.toString().substring(0, config.startDate.toString().indexOf(':') - 3));
    }
    if (config.finishDate != null) {
        config.finishDate = new Date(config.finishDate.replaceAll("-", '/'));
    } else {
        config.finishDate = new Date();
        config.finishDate.setFullYear(config.finishDate.getFullYear() + 30);
        console.log("No finish date given. Defaulting to: " + config.finishDate.toString().substring(0, config.startDate.toString().indexOf(':') - 3));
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

function determineRootAWSDir() {
    if (config.product == "300") {
        config['rootAWSDir'] = 'account_data';
    } else {
        config['rootAWSDir'] = 'smb_account_data';
    }
}


async function findFirstFile() {
    logMessageWithStars("Attempting to find the 1st file to download...");
    await findStartYear();
    parseStartDateInfo();
    var response = null;
    var daysAttempted = 0;
    // We will always find an attachment or the findStartYear function would've exited the program early
    while (response == null || response.KeyCount == 0) {
        
        // If we've queried before to no avail, try the next day
        if (response != null) {
            config.startDate.setDate(config.startDate.getDate() + 1);
            parseStartDateInfo();
        }
        if (daysAttempted % (10 ** (config.verbose - 2 < 0 ? 0 : (config.verbose - 2))) == 0) {
            console.log(` - ${daysAttempted}: trying date: ${config.startMonth}/${config.startDay}/${config.startYear}`);
        }
        const listInput = {
            Bucket: config.bucket,
            EncodingType: "url",
            MaxKeys: 1,
            Prefix: path.posix.join(`${config.rootAWSDir}`, `${config.companyId}`, `content`, `${config.startYear}`, `${config.startMonth}`, `${config.startDay}`)
        };
        const command = new ListObjectsV2Command(listInput);
        response = await s3.send(command);
        daysAttempted++;
    }
    console.log(`   - Attachments found on date: ${config.startMonth}/${config.startDay}/${config.startYear}`);
    console.log(`   - File: ${response.Contents[0].Key}`);
    return new FileToDownload(response.Contents[0].Key, config.regex);
   
}

async function findStartYear() {
    parseStartDateInfo();
    var response = null;
    var yearsAttempted = 0;
    while ((response == null || response.KeyCount == 0) && config.startDate.getFullYear() <= config.finishDate.getFullYear()) {
        // If we've queried before to no avail, try the next year
        if (response != null) {
            config.startDate.setFullYear(config.startDate.getFullYear() + 1);
            config.startDate.setDate(1);
            config.startDate.setMonth(0);
            parseStartDateInfo();
        }
        if (yearsAttempted % (10 ** (config.verbose - 2 < 0 ? 0 : (config.verbose - 2))) == 0) {
            console.log(` - ${yearsAttempted}: trying start year: ${config.startDate.getFullYear()}`);
        }
        const listInput = {
            Bucket: config.bucket,
            EncodingType: "url",
            MaxKeys: 1,
            Prefix: path.posix.join(`${config.rootAWSDir}`, `${config.companyId}`, `content`, `${config.startYear}`)
        };
        const command = new ListObjectsV2Command(listInput);
        response = await s3.send(command);
        yearsAttempted++;
    }
    if (config.startDate.getFullYear() > config.finishDate.getFullYear()) {
        console.log("Error: Invalid date range. No attachments found in specified date range.")
        console.log("Double check your id, environment, product, and start & finish dates")
        exit();
    } else {
        console.log(`   - Attachments found in year: ${config.startDate.getFullYear()}`);
    }
}

function parseStartDateInfo() {
    if (config.startDate != null) {
        config.startYear = config.startDate.getFullYear();
        config.startMonth = (config.startDate.getMonth() + 1).toString().padStart(2, '0');
        config.startDay = (config.startDate.getDate()).toString().padStart(2, '0');
    }
}

async function makeInitialDirectory() {
    try {
        config.base_dir = await fs.mkdtemp(path.join(`${process.env.HOME}`, `s3DownloadsFolder-`));
    } catch(err) {
        if (err.code !== 'EEXIST') {
            await cleanUpFiles();
            throw err;
        }
    }
}

async function downloadAttachments(firstFile) {
    logMessageWithStars("Beginning file download");
    var fileFrequencyStr = "";
    if (config.verbose != "0") {
        fileFrequencyStr = `${10 ** config.verbose}th `;
    }
    console.log(`Note: Script will log every ${fileFrequencyStr}file downloaded to the console (based on verbose level ${config.verbose})`)
    var numFilesDownloaded = 0;
    if (firstFile.shouldBeDownloaded(config.startDate, config.finishDate)) {
        if (numFilesDownloaded == 0) {
            config.firstYear = firstFile.year;
        }
        await downloadFile(firstFile, numFilesDownloaded);
        numFilesDownloaded++;
    }
    var reachedFinishDate = false;
    do {
        const listInput = {
            Bucket: config.bucket,
            EncodingType: "url",
            ContinuationToken: config.continuationToken,
            StartAfter: firstFile.filepath
        };
        const listObjectsCommand = new ListObjectsV2Command(listInput);
        const listObjectsResponse = await s3.send(listObjectsCommand);
        config.continuationToken = listObjectsResponse.NextContinuationToken;
        // Go through all files listed and check if they should be downloaded or not
        for (var i = 0; i < listObjectsResponse.KeyCount && !reachedFinishDate; i++) {
            const fileToDownload = new FileToDownload(listObjectsResponse.Contents[i].Key, config.regex);
            if (fileToDownload.shouldBeDownloaded(config.startDate, config.finishDate)) {
                if (numFilesDownloaded == 0) {
                    config.firstYear = fileToDownload.year;
                }
                await downloadFile(fileToDownload, numFilesDownloaded);
                numFilesDownloaded++;
            } else if (!fileToDownload.isCacheFile() && !fileToDownload.isWithinDates(config.startDate, config.finishDate)) {
                reachedFinishDate = true;
            }
        }
    } while (config.continuationToken != null && !reachedFinishDate);
    logMessageWithStars("Finished downloading files. Zipping");
}

async function downloadFile(fileToDownload, numFilesDownloaded) {
    if (numFilesDownloaded % (10 ** config.verbose) == 0) {
        console.log(` - ${numFilesDownloaded}: ${fileToDownload.filepath}`);
    }
    const getObjectInput = { 
        Bucket: config.bucket, 
        Key: fileToDownload.filepath
    };
    const command = new GetObjectCommand(getObjectInput);
    const response = await s3.send(command);
    const fileContent = await response.Body.transformToByteArray();
    const buffer = Buffer.from(fileContent);
    if (config.level != "0" && config.firstYear != fileToDownload.year && !config.isMultipleYears) {
        config.isMultipleYears = true;
        await putFilesInYearDirs(config.firstYear);
    }
    const filename = fileToDownload.getFilename(config.level, config.isMultipleYears);
    if (config.level != "0") {
        await makeNecessaryDirectories(filename);
    }
    try {
        await fs.writeFile(path.join(`${config.base_dir}`, `${filename}`), buffer);
    } catch(err) {
        console.log("Error writing to file with name: " + filename);
        await cleanUpFiles();
        throw err;
    }
}

async function putFilesInYearDirs(year) {
    const temp_dirname = await fs.mkdtemp(path.join(`${process.env.HOME}`, `${year}-`));
    await fs.rmdir(temp_dirname);
    await fs.rename(config.base_dir, temp_dirname);
    await makeInitialDirectory();
    await fse.move(temp_dirname, path.join(`${config.base_dir}`, `${year}`));
}

async function makeNecessaryDirectories(filename) {
    try {
        await fs.mkdir(path.join(`${config.base_dir}`, `${path.dirname(filename)}`), { recursive: true });
    } catch (err) {
        if (err.code !== 'EEXIST') {
            console.log("Error making directory ");
            await cleanUpFiles();
            throw err;
        }
    }
}

async function zipAttachments() {
    try {
        await zip(config.base_dir, path.join(`${process.env.HOME}`, `${config.outputFile}`));
    } catch(err) {
        console.log(`Unable to zip folder: ${config.base_dir}`);
        await cleanUpFiles();
        throw err;
    }
    
}

async function cleanUpFiles() {
    if (config.base_dir != null) {
        try {
            await fs.rm(config.base_dir, { recursive: true, force: true });
        } catch(err) {
            console.log(`Unable to clean up files from dir: ${config.base_dir}`);
            throw err;
        }
    }
}

// Equivalent to if __name__ == "__main__" in js es6
if (process.argv[1] === fileURLToPath(import.meta.url)) {
    main();
}