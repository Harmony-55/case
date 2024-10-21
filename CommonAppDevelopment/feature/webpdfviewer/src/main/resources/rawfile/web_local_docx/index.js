(() =>{
    const fileInput = document.querySelector("#files");
    const renderDom = document.querySelector("#container");
    fileInput.addEventListener('change', fileChange);

    function fileChange(ev) {
        const file = fileInput.files[0];
        if (!file) {
            return;
        }

        docx.renderAsync(file, renderDom);
    }

    function  destroy(params) {
        fileInput.removeEventListener('change', fileChange);
    }
})()