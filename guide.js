const input=document.querySelector("input")
const topics=Array.from(document.querySelectorAll("details"))
input.addEventListener("input",()=>{
    const term=input.value.toLowerCase().trim()
    for(const entry of topics){
        entry.hidden=!entry.textContent.toLowerCase().includes(term)
        entry.open=term ? !entry.hidden : entry===topics[0]
    }
    document.querySelector("#none").hidden=topics.some(entry=>!entry.hidden)
})
