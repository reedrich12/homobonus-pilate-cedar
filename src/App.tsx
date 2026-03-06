import { ReactFlowProvider } from '@xyflow/react'
import Canvas from './components/Canvas'

function App() {
  return (
    <div className="w-full h-screen">
      <ReactFlowProvider>
        <Canvas />
      </ReactFlowProvider>
    </div>
  )
}

export default App
