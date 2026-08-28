// This file is required by the index.html file and will
// be executed in the renderer process for that window.
// All of the Node.js APIs are available in this process.

const customTitlebar = require('custom-electron-titlebar');
const { remote, shell } = require("electron");
 
new customTitlebar.Titlebar({
    backgroundColor: customTitlebar.Color.fromHex('#fff'),
    maximizable: false,
    menu: false
});

var child = require('child_process').exec;
const fs = require('fs');
var currData = null;
var jsonData = null;

openOrRun = function (path, params = ''){
  child('"'+__dirname+'\\'+path+'" ' +params, function(err, data) {
    if(err){
       console.error(err);
       return;
    }
  });
}

readJSON = function (path){
  let rawdata = fs.readFileSync(__dirname+'\\'+path);  
  let jsonObject = JSON.parse(rawdata);  
  
  return jsonObject
}

emptyNavBar = function() {
  var navBar = document.getElementById("navBar");
  while (navBar.firstChild) {
    navBar.removeChild(navBar.firstChild);
  }
}

emptyContent = function() {
  var mainContent = document.getElementById("mainContent");
  while (mainContent.firstChild) {
    mainContent.removeChild(mainContent.firstChild);
  }
}

emptyPage = function() {
  emptyContent();
  emptyNavBar();

  document.getElementById("sideBar").style.display = "none";
  document.getElementById("mainContent").style.left = "0px";
}

showLangSelect = function() {
  emptyPage();
  
  var mainContent = document.getElementById("mainContent");

  mainContent.innerHTML = '<h4>Bitte wählen Sie eine Sprache:</h4><h4>Please select a language:</h4><br><div onclick="setGerman()" class=\"langItem\"><img class=\"flag\" src=\"images/DE_icon.png\">Deutsch</div><br><div onclick="setEnglish()" class=\"langItem\"><img class=\"flag\" src=\"images/US_icon.png\">English</div>';
}

fillNavbar = function() {
  document.getElementById("sideBar").style.display = "block";
  document.getElementById("mainContent").style.left = "25%";
  var navBar = document.getElementById("navBar");

  currData.forEach(function(element, idx) {
    var node = document.createElement("LI"); 
    var textnode = document.createTextNode(element.title);     
    
    node.addEventListener("click", function(e) {
      fillPage(idx);
    }, false);
        
    node.appendChild(textnode);                     
    navBar.appendChild(node); 
  });

  fillPage(0);
}

fillPage = function(idx) {
  emptyContent();
  var content = document.getElementById("mainContent");
  titlenode = document.createElement("h1");
  titlenode.appendChild(document.createTextNode(currData[idx].title));
  titlenode.style.fontSize = "12pt";
  titlenode.style.fontWeight = "normal";
  content.appendChild(titlenode);
  content.appendChild(document.createElement("br"));

  if(currData[idx].description){
    descDivNode = document.createElement("div");
    descNode = document.createElement("p");
    descNode.innerHTML = currData[idx].description;
    descNode.style.width = "280px";
    descNode.style.fontSize = "9pt";

    descDivNode.appendChild(descNode);

    content.appendChild(descDivNode);
    content.appendChild(document.createElement("br"));
  }

  if(currData[idx].links){
    if(!Array.isArray(currData[idx].links)){
      currData[idx].links = [currData[idx].links];
    }
    currData[idx].links.forEach(function(element, linkIdx){
      linkNode = document.createElement("a");
      linkNode.setAttribute('href', "JavaScript:Void(0)");
      linkNode.addEventListener("click", function(e) {
        shell.openExternal(currData[idx].links[linkIdx].url)
      }, false);

      imgNode = document.createElement("img");
      imgNode.src = "images/download.png";
      imgNode.style.paddingRight = "8px";
      imgNode.style.marginBottom = "-8px";

      linkNode.appendChild(imgNode);
      linkNode.appendChild(document.createTextNode(currData[idx].links[linkIdx].text));

      content.appendChild(linkNode);
      content.appendChild(document.createElement("br"));
    })
    content.appendChild(document.createElement("br"));
  }
  
  if(currData[idx].image){
    imgNode = document.createElement("img");
    imgNode.src = currData[idx].image;
    imgNode.classList.add('descImage');

    content.appendChild(imgNode);
  }

  if(currData[idx].buttons){
    if(!Array.isArray(currData[idx].buttons)){
      currData[idx].buttons = [currData[idx].buttons];
    }
    currData[idx].buttons.forEach(function(element, btnIdx){
      buttonNode = document.createElement("button");
      buttonNode.innerHTML = currData[idx].buttons[btnIdx].text;
      buttonNode.addEventListener("click", function(e) {
        openOrRun(currData[idx].buttons[btnIdx].path, currData[idx].buttons[btnIdx].params);
      }, false);
      content.appendChild(buttonNode);
      content.appendChild(document.createElement("br"));
    })
    content.appendChild(document.createElement("br"));
  }

  if(currData[idx].downloads){
    if(!Array.isArray(currData[idx].downloads)){
      currData[idx].downloads = [currData[idx].downloads];
    }
    currData[idx].downloads.forEach(function(element, btnIdx){
      buttonNode = document.createElement("button");
      buttonNode.innerHTML = currData[idx].downloads[btnIdx].text;
      buttonNode.addEventListener("click", function(e) {
        saveFileAs(currData[idx].downloads[btnIdx].defaultName, currData[idx].downloads[btnIdx].path);
      }, false);
      content.appendChild(buttonNode);
      content.appendChild(document.createElement("br"));
    })
    content.appendChild(document.createElement("br"));
  }

  if(currData[idx].pdfs){
    if(!Array.isArray(currData[idx].pdfs)){
      currData[idx].pdfs = [currData[idx].pdfs];
    }
    currData[idx].pdfs.forEach(function(element, btnIdx){
      imgNode = document.createElement("img");
      imgNode.src = "images\\PDF.png";
      imgNode.style.cursor = "pointer";
      imgNode.style.maxHeight = "24px";
      imgNode.style.marginBottom = "-7px";
      imgNode.addEventListener("click", function(e) {
        openOrRun(currData[idx].pdfs[btnIdx].path);
      }, false);

      spanNode = document.createElement("span");
      spanNode.innerHTML = currData[idx].pdfs[btnIdx].text;
      spanNode.style.width = "20%";
      spanNode.style.color = "#ff8800";
      spanNode.style.paddingLeft = "15px";
      spanNode.style.cursor = "pointer";
      spanNode.addEventListener("click", function(e) {
        openOrRun(currData[idx].pdfs[btnIdx].path);
      }, false);

      content.appendChild(imgNode);
      content.appendChild(spanNode);
      content.appendChild(document.createElement("br"));
      content.appendChild(document.createElement("br"));
    })
  }
}

setGerman = function() {
  emptyPage();
  currData = jsonData.german;
  fillNavbar();
}

setEnglish = function() {
  emptyPage();
  currData = jsonData.english;
  fillNavbar();
}

saveFileAs = function(proposedName, fileLocation) {
  const currentWindow = remote.getCurrentWindow();
  let savePromise = remote.dialog.showSaveDialog(currentWindow,{
    defaultPath: proposedName
  });

  if(savePromise != null){
    fs.copyFile(fileLocation, savePromise, (err) => {
      if(err) remote.dialog.showErrorBox('Error copying file', 'There was a problem copying the file to ' + savePromise + '. Please try saving the file somewhere else.');
    });
  }
}

showLangSelect();

jsonData = readJSON('data.json');
console.log(jsonData)