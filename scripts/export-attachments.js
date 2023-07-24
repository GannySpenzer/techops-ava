// Load the SDK and any functions needed for JavaScript
import { S3Client, 
    ListBucketsCommand 
} from '@aws-sdk/client-s3';

import promptSync from 'prompt-sync';

import { fileURLToPath } from "url";

import { Command, Option } from "commander";
const program = new Command()

program
  .version('1.0.0', '-v, --version')
  .usage('[OPTIONS]...')
  .addOption(new Option('-e, --env <value>', 'environment (dev/stage/prod)').choices(['dev', 'stage', 'prod']))
  .addOption(new Option('-p, --product <value>', 'product (100/300)').choices(['100', '300']))
  .option('-i, --id <value>', 'account company id')
  .option('-s, --start-date <date>', '(optional) start date in the form x-y-z')
  .option('-f, --finish-date <date>', '(optional) finish date in the form x-y-z')
  .option('-o, --output-file <file>', 'zip file output name')
  .addOption(new Option('-l, --level <value>', 'group by level (0/1/2)').choices(['0', '1', '2']))
  .option('-f, --filter <pattern>', "(optional) filter to export files by certain criteria (e.g., *.pdf)")
  .option('-a, --askOptional', 'when the script is run, ask for input of optional parameters (filter and start & finish dates)')
  .parse(process.argv)
  .showHelpAfterError();

var config = program.opts()
const prompt = promptSync();
const TERMINAL_WIDTH = 80;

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
    var decision = prompt(`Would you like to enter a ${keyName.replaceAll("-", " ")} [y/n]: `);
    while (decision.toLowerCase() != 'y' && decision.toLowerCase() != "n") {
        console.log(`Error: Received '${decision}' but expected [y/n]`);
        decision = prompt(`Would you like to enter a ${keyName.replaceAll("-", " ")} [y/n]: `);
    }
    if (decision.toLowerCase() == "y") {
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
    if (config.id == null) {
        config['id'] = prompt("Please enter the account company id: ");
    }
   
    if (config.outputFile == null) {
        config['zip-file-output-name'] = prompt("Please enter the zip file output name: ")
    }
    if (config.level == null) {
        repeatedlyPrompt("Please enter the level you want to group by. Possible levels include:\n\
    0 - All attachments are in the same directory\n    1 - Attachments are grouped in subdirectories by month\n\
    2 - Attachments are grouped in subdirectories by month, and then further grouped in subdirectories by day",
        "level", ["0", "1", "2"]);
    }
    if (config.askOptional) {
        if (config.startDate == null) {
            optionallyPrompt("Please enter the start date in the form x-y-z", "start-date");
        }
        if (config.finishDate == null) {
            optionallyPrompt("Please enter the finish date in the form x-y-z", "finish-date");
        }
        if (config.filter == null) {
            optionallyPrompt("Please enter a filter to only export files by a certain criteria (e.g., *.jpg, *.pdf, WorkOrder*)", "filter")
        }
    }
}


function main() {
    logMessageWithStars(`Welcome to the attachment export script`);
    readInput()
    
}

// Create S3 service object
const s3 = new S3Client({ region: "us-east-1" });

// Call S3 to list the buckets
// try {
//     const listBucketsCommand = new ListBucketsCommand({})
//     const buckets = await s3.send(listBucketsCommand);
//     console.log("Success. Buckets are:")
//     console.log(buckets)
// } catch(err) {
//     console.log("Error: " + err)
// }

// Equivalent to if __name__ == "__main__" in js es6
if (process.argv[1] === fileURLToPath(import.meta.url)) {
    main()
}