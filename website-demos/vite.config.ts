import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// Builds each demo into website/js/demos as one ES module and one stylesheet, so the
// site itself stays static: GitHub Pages serves the built files, no build step there.
// The site's own colored icons (website/js/art.js) stay external, loaded from ../art.js.
export default defineConfig({
  plugins: [react()],
  define: { 'process.env.NODE_ENV': JSON.stringify('production') },
  build: {
    outDir: '../website/js/demos',
    emptyOutDir: true,
    minify: true,
    lib: { entry: { demos: 'mount.tsx' }, formats: ['es'], cssFileName: 'demos' },
    rollupOptions: { external: ['marlow-art'], output: { paths: { 'marlow-art': '../art.js' } } },
  },
})
