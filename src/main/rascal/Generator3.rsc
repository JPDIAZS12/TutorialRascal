module Generator3

import IO;
import Set;
import List;
import AST;
import Syntax;
import String;
import Parser;
import Implode;

str generator3(cast) {
    ast = implode(cast);
    rVal = 
        "Info of the planning DepartmentABC
        'All Persons:
        '";
    for (p <- {name | /personTasks(name, _) := ast}) {
        rVal += "        <p>\n";
    }
    rVal +=
        "All actions of tasks:
        '======
        '";
    rVal += printTaskWithDuration(ast);
    rVal +=
        "
        '=====
        'Other way of listing all tasks:
        '        <printTaskWithoutDuration(ast)>
        '";
    return rVal;
}

str printTaskWithDuration(ast) {
    rVal = [];
    comp = [ <action, prio, duration> | /task(action, prio, duration) := ast ];
    for (<a, p, d> <- comp) {
        rVal += "        <printAction(a)> <p> <printDuration(d)>";
    }
    return intercalate(" &\n", rVal);
}

str printTaskWithoutDuration(ast) {
    rVal = [];
    for (<a, p> <- { <action, prio> | /task(action, prio, _) := ast }) {
        rVal += "<printAction(a)> <p>";
    }
    return intercalate(" ,\n", rVal);
}

str printAction(action) {
    visit (action) {
        case lunchAction(location): return "Lunch at location <location>";
        case meetingAction(topic):  return "Meeting with topic <replaceAll(topic, "\"", "")>";
        case paperAction(report):   return "Paper for journal <report>";
        case paymentAction(amount): return "Pay <amount> Euro";
    }
    return "Unknown action!";
}

str printDuration(duration) {
    visit (duration) {
        case duration(dl, unit): {
            u = "";
            visit (unit) {
                case minute(): u = "m";
                case hour():   u = "h";
                case day():    u = "d";
                case week():   u = "w";
            }
            return "with duration: <dl> <u>";
        }
    }
    return "";
}

void main() {
    cast = parsePlanning(|project://rascaldsl/instance/spec1.tdsl|);
    rVal = generator3(cast);
    println(rVal);
    writeFile(|project://rascaldsl/instance/output/generator3.txt|, rVal);
}