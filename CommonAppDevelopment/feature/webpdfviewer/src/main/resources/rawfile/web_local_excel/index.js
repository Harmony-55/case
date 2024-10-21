(() =>{
    function renderExcel(file) {
        if (!file) {
            console.log(`文件不存在`)
            return;
        }
        fileToBase64(file).then((base64) =>{
            console.log(`文件转base64格式成功`)
            const wb = XLSX.read(base64);
            const wsname = wb.SheetNames[0];
            let ws = wb.Sheets[wsname];
            const renderDom = document.querySelector('#container');
            renderDom.innerHTML = XLSX.utils.sheet_to_html(ws);
        }).catch((error) =>{
            console.error(error)
        })

    }

    function fileToBase64(file) {
        return new Promise((resolve, reject) =>{
            const reader = new FileReader();
            reader.readAsDataURL(file);
            reader.addEventListener("load", () => {
                console.log(`读取文件成功：${file.name}`)
                resolve(reader.result.split(',')[1])
            });
            reader.addEventListener("error", (error) => {
                reject(`读取文件时发生错误：${file.name}`)
            });
        })

    }

    const fileInput = document.querySelector('#files');
    fileInput.addEventListener('change', fileChange)

    function fileChange(ev) {
        const file = fileInput.files[0]
        renderExcel(file)
    }

    function destroy() {
        fileInput.removeEventListener('change', fileChange)
    }

})()